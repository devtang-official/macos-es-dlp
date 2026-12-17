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
    return @[@(ES_EVENT_TYPE_AUTH_CREATE)];
}

- (BOOL)shouldAllowMessage:(const es_message_t *)message {
    if (![self isSharingdProcess:message->process]) return YES;
    
    
    const es_event_create_t *create = &message->event.create;
    if (create->destination_type != ES_DESTINATION_TYPE_NEW_PATH) return YES;
    
    es_string_token_t dir = create->destination.new_path.dir->path;
    es_string_token_t filename = create->destination.new_path.filename;
    
    // 보내기: 전송마다 만드는 목록 파일(airdrop-*-bom)을 막는다. 파일 위치와 관계없이 막힌다.
    if ([self isAirDropBomCreateInDir:dir filename:filename]) {
        DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"deny create bom %@/%@", [self stringFromToken:dir], [self stringFromToken:filename]);
        return NO;
    }
    
    // 받기: sharingd 임시 폴더에 파일을 만들지 못하게 한다.
    if (![self isAirDropReceiveDir:dir]) return YES;
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"deny create %@", [self stringFromToken:dir]);
    
    return NO;
}

- (NSString *)targetForMessage:(const es_message_t *)message {
    const es_event_create_t *create = &message->event.create;
    if (create->destination_type != ES_DESTINATION_TYPE_NEW_PATH) return nil;

    es_string_token_t dir = create->destination.new_path.dir->path;
    es_string_token_t filename = create->destination.new_path.filename;
    if ([self isAirDropBomCreateInDir:dir filename:filename]) {
        return [NSString stringWithFormat:@"보내기 %@/%@", [self stringFromToken:dir], [self stringFromToken:filename]];
    }
    if ([self isAirDropReceiveDir:dir]) return @"받기";
    return nil;
}

#pragma mark - Private method -
- (BOOL)isAirDropBomCreateInDir:(es_string_token_t)dir filename:(es_string_token_t)filename {
    return [self token:dir containsString:"group.com.apple.sharingd"] && [self token:filename hasPrefix:"airdrop-"];
}

- (BOOL)isAirDropReceiveDir:(es_string_token_t)dir {
    return [self token:dir containsString:"/T/com.apple.sharingd"];
}

- (BOOL)isSharingdProcess:(const es_process_t *)process {
    if (!process->is_platform_binary) return NO;
    
    static const char *const sharingd_id = "com.apple.sharingd";
    es_string_token_t signingId = process->signing_id;
    return signingId.length == strlen(sharingd_id) && strncmp(signingId.data, sharingd_id, signingId.length) == 0;
}

- (BOOL)token:(es_string_token_t)token hasPrefix:(const char *)prefix {
    size_t length = strlen(prefix);
    return token.length >= length && strncmp(token.data, prefix, length) == 0;
}

- (BOOL)token:(es_string_token_t)token containsString:(const char *)needle {
    return memmem(token.data, token.length, needle, strlen(needle)) != NULL;
}

@end
