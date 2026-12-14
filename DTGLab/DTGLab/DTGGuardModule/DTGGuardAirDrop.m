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
    if(![self isSharingdProcess:message->process]) return YES;
    
    const es_event_create_t *create = &message->event.create;
    es_string_token_t dir = create->destination_type == ES_DESTINATION_TYPE_NEW_PATH ?
                            create->destination.new_path.dir->path : create->destination.existing_file->path;
    
    if (![self token:dir containsString:"/T/com.apple.sharingd"]) return YES;
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"deny create %.*s", (int)dir.length, dir.data);
    
    return NO;
}

#pragma mark - Private method -
- (BOOL)isSharingdProcess:(const es_process_t *)process {
    if (!process->is_platform_binary) return NO;

    static const char *const sharingd_id = "com.apple.sharingd";
    es_string_token_t signingId = process->signing_id;
    return signingId.length == strlen(sharingd_id) && strncmp(signingId.data, sharingd_id, signingId.length) == 0;
}

- (BOOL)token:(es_string_token_t)token containsString:(const char *)needle {
    return memmem(token.data, token.length, needle, strlen(needle)) != NULL;
}
@end
