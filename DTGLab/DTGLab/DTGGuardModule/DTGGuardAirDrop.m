//
//  DTGGuardAirDrop.m
//  DTGLab
//
//  Created by devtang on 12/14/26.
//

#import "DTGGuardAirDrop.h"
#import "DTGLogger.h"

@implementation DTGGuardAirDrop

#pragma mark - Override method -
- (DTGPolicyType)policyType {
    return DTG_POLICY_AIRDROP;
}

- (NSArray<NSNumber *> *)eventTypes {
    return @[@(ES_EVENT_TYPE_AUTH_CREATE), @(ES_EVENT_TYPE_AUTH_OPEN)];
}

- (BOOL)shouldAllowMessage:(const es_message_t *)message {
    if (![self isSharingdProcess:message->process]) return YES;

    // 보내기: sharingd가 원본을 직접 읽어 보내므로 읽기를 막는다.
    if (message->event_type == ES_EVENT_TYPE_AUTH_OPEN) {
        es_string_token_t path = message->event.open.file->path;
        if (![self isUserFilePath:path]) return YES;
        DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"deny open %@", [self stringFromToken:path]);
        return NO;
    }

    // 받기: sharingd 임시 폴더에 파일을 만들지 못하게 한다.
    const es_event_create_t *create = &message->event.create;
    es_string_token_t dir = create->destination_type == ES_DESTINATION_TYPE_NEW_PATH ?
                            create->destination.new_path.dir->path : create->destination.existing_file->path;
    
    if (![self token:dir containsString:"/T/com.apple.sharingd"]) return YES;
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"deny create %@", [self stringFromToken:dir]);
    
    return NO;
}

#pragma mark - Private method -
- (BOOL)isSharingdProcess:(const es_process_t *)process {
    if (!process->is_platform_binary) return NO;

    static const char *const sharingd_id = "com.apple.sharingd";
    es_string_token_t signingId = process->signing_id;
    return signingId.length == strlen(sharingd_id) && strncmp(signingId.data, sharingd_id, signingId.length) == 0;
}

- (BOOL)isUserFilePath:(es_string_token_t)path {
    if ([self token:path hasPrefix:"/Volumes/"]) return YES;
    if (![self token:path hasPrefix:"/Users/"]) return NO;

    const char *name = path.data + strlen("/Users/");
    size_t name_length = path.length - strlen("/Users/");
    const char *slash = memchr(name, '/', name_length);
    if (!slash) return NO;

    // 홈 폴더의 Library 아래는 sharingd가 평소에 쓰는 파일이다.
    es_string_token_t sub = { .length = name_length - (size_t)(slash + 1 - name), .data = slash + 1 };
    static const char *const library = "Library";
    if (![self token:sub hasPrefix:library]) return YES;
    return sub.length > strlen(library) && sub.data[strlen(library)] != '/';
}

- (NSString *)stringFromToken:(es_string_token_t)token {
    return [[NSString alloc] initWithBytes:token.data length:token.length encoding:NSUTF8StringEncoding];
}

- (BOOL)token:(es_string_token_t)token hasPrefix:(const char *)prefix {
    size_t length = strlen(prefix);
    return token.length >= length && strncmp(token.data, prefix, length) == 0;
}

- (BOOL)token:(es_string_token_t)token containsString:(const char *)needle {
    return memmem(token.data, token.length, needle, strlen(needle)) != NULL;
}
@end
