//
//  DTGGuardScreenCapture.m
//  DTGLab
//
//  Created by devtang on 12/11/26.
//

#import "DTGGuardScreenCapture.h"
#import "DTGLogger.h"
#import <sqlite3.h>

#define DTG_TCC_DATABASE_PATH  "/Library/Application Support/com.apple.TCC/TCC.db"

@interface DTGGuardScreenCapture ()
{
    // ES 클라이언트를 만들기 전에 채우고 이후에는 핸들러에서 읽기만 한다. 실행 중에 다시 채우면 핸들러와 경쟁한다.
    NSSet<NSString *> *_tcc_bundle_ids;
    NSArray<NSString *> *_tcc_paths;
}
@end

@implementation DTGGuardScreenCapture
#pragma mark - Public method -
- (BOOL)startPolicyGuard {
    //tcc screen recording app list initialized.
    [self loadScreenCaptureApps];
    
    return [super startPolicyGuard];
}

#pragma mark - Override method -
- (DTGPolicyType)policyType {
    return DTG_POLICY_SCREEN_CAPTURE;
}

- (NSArray<NSNumber *> *)eventTypes {
    return @[@(ES_EVENT_TYPE_AUTH_EXEC)];
}

- (BOOL)shouldAllowMessage:(const es_message_t *)message {
    const es_process_t *target = message->event.exec.target;
    if (![self isScreenCaptureProcess:target]) return YES;

    es_string_token_t path = target->executable->path;
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"deny exec %.*s", (int)path.length, path.data);
    return NO;
}

#pragma mark - Private method -
- (BOOL)isScreenCaptureProcess:(const es_process_t *)process {
    es_string_token_t signingId = process->signing_id;
    
    // 1. Apple screencapture check
    if (process->is_platform_binary) {
        static const char *const capture_id = "com.apple.screencapture";
        return signingId.length == strlen(capture_id) && strncmp(signingId.data, capture_id, signingId.length) == 0;
    }
    
    // 2. tcc screen capture check
    NSString *signing = [self stringFromToken:signingId];
    if ([_tcc_bundle_ids containsObject:signing]) return YES;
    
    NSString *path = [self stringFromToken:process->executable->path];
    for (NSString *client in _tcc_paths) {
        if ([path isEqualToString:client] || [path hasPrefix:[client stringByAppendingString:@"/"]]) return YES;
    }
    return NO;
}

- (NSString *)stringFromToken:(es_string_token_t)token {
    if (token.length == 0) return @"";
    return [[NSString alloc] initWithBytes:token.data length:token.length encoding:NSUTF8StringEncoding] ?: @"";
}

- (void)loadScreenCaptureApps {
    NSMutableSet<NSString *> *bundleIds = [NSMutableSet set];
    NSMutableArray<NSString *> *paths = [NSMutableArray array];
    
    sqlite3 *db = NULL;
    sqlite3_stmt *stmt = NULL;
    // client_type 0: 번들 ID, 1: 경로 / auth_value 2: 허용
    const char *sql = "SELECT client, client_type FROM access "
                      "WHERE service = 'kTCCServiceScreenCapture' AND auth_value = 2";
    
    if (sqlite3_open_v2(DTG_TCC_DATABASE_PATH, &db, SQLITE_OPEN_READONLY, NULL) != SQLITE_OK ||
        sqlite3_prepare_v2(db, sql, -1, &stmt, NULL) != SQLITE_OK) {
        DTG_LOG(DTG_LOG_LEVEL_ERROR, @"TCC.db read failed: %s", sqlite3_errmsg(db));
    } else {
        while (sqlite3_step(stmt) == SQLITE_ROW) {
            const char *client = (const char *)sqlite3_column_text(stmt, 0);
            if (!client) continue;
            if (sqlite3_column_int(stmt, 1) == 0) [bundleIds addObject:@(client)];
            else [paths addObject:@(client)];
        }
    }
    sqlite3_finalize(stmt);
    sqlite3_close(db);
    
    _tcc_bundle_ids = bundleIds;
    _tcc_paths = paths;
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"screen capture apps: %@ / %@",
            [bundleIds.allObjects componentsJoinedByString:@", "], [paths componentsJoinedByString:@", "]);
}
@end
