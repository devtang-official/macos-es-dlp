//
//  DTGPolicyEventLog.m
//  DTGLab
//
//  Created by devtang on 12/18/26.
//

#import "DTGPolicyEventLog.h"
#include <pwd.h>

static dispatch_queue_t g_queue;
static NSFileHandle *g_file;
static NSDateFormatter *g_formatter;

@implementation DTGPolicyEventLog

#pragma mark - Class method -
+ (void)initialize {
    if (self != [DTGPolicyEventLog class]) return;

    g_queue = dispatch_queue_create("com.devtang.dtgclient.eventlog", DISPATCH_QUEUE_SERIAL);
    g_formatter = [[NSDateFormatter alloc] init];
    g_formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    g_formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
}

+ (BOOL)openAtPath:(NSString *)path {
    __block BOOL opened = NO;
    dispatch_sync(g_queue, ^{
        [g_file closeAndReturnError:NULL];
        g_file = nil;

        NSFileManager *fm = [NSFileManager defaultManager];
        NSString *dir = [path stringByDeletingLastPathComponent];
        if (![fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions: @0755} error:NULL]) return;
        if (![fm fileExistsAtPath:path] &&
            ![fm createFileAtPath:path contents:nil attributes:@{NSFilePosixPermissions: @0644}]) return;

        g_file = [NSFileHandle fileHandleForWritingAtPath:path];
        opened = g_file && [g_file seekToEndReturningOffset:NULL error:NULL];
        if (!opened) g_file = nil;
    });
    return opened;
}

+ (void)appendEvent:(DTGPolicyEvent *)event {
    dispatch_async(g_queue, ^{
        if (!g_file) return;
        NSString *line = [self lineFromEvent:event];
        [g_file writeData:[line dataUsingEncoding:NSUTF8StringEncoding] error:NULL];
    });
}

+ (void)close {
    dispatch_sync(g_queue, ^{
        [g_file closeAndReturnError:NULL];
        g_file = nil;
    });
}

#pragma mark - Private method -
+ (NSString *)lineFromEvent:(DTGPolicyEvent *)event {
    NSMutableString *line = [NSMutableString stringWithFormat:@"[%@] %@ %@ [사용자:%@(%u)] [프로세스:%@(%d)]",
                             [g_formatter stringFromDate:event.timestamp],
                             [self policyName:event.policyType],
                             [self actionName:event.action],
                             [self userNameForUid:event.uid], event.uid,
                             [self oneLine:event.processPath], event.pid];
    if (event.target) [line appendFormat:@" [%@]", [self oneLine:event.target]];
    if (event.detail) [line appendFormat:@" [%@]", [self oneLine:event.detail]];
    [line appendString:@"\n"];
    return line;
}

+ (NSString *)oneLine:(NSString *)string {
    return [[string stringByReplacingOccurrencesOfString:@"\n" withString:@" "]
                    stringByReplacingOccurrencesOfString:@"\r" withString:@" "];
}

+ (NSString *)userNameForUid:(uid_t)uid {
    struct passwd pwd;
    struct passwd *result = NULL;
    char buf[1024];
    if (getpwuid_r(uid, &pwd, buf, sizeof(buf), &result) != 0 || !result) return @"?";
    return @(pwd.pw_name);
}

+ (NSString *)policyName:(DTGPolicyType)policy {
    switch (policy) {
        case DTG_POLICY_EXTERNAL_VOLUME: return @"외부 저장장치";
        case DTG_POLICY_SCREEN_CAPTURE:  return @"화면 캡처";
        case DTG_POLICY_PRINT:           return @"프린트";
        case DTG_POLICY_AIRDROP:         return @"AirDrop";
        case DTG_POLICY_WATERMARK:       return @"워터마크";
        default:                         return [NSString stringWithFormat:@"정책(%ld)", (long)policy];
    }
}

+ (NSString *)actionName:(DTGPolicyAction)action {
    switch (action) {
        case DTG_POLICY_ACTION_BLOCK:  return @"차단";
        case DTG_POLICY_ACTION_DETECT: return @"탐지";
        default:                       return [NSString stringWithFormat:@"동작(%ld)", (long)action];
    }
}

@end
