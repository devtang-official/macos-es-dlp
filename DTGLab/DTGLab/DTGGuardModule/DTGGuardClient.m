//
//  DTGGuardClient.m
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import "DTGGuardClient.h"
#import "DTGCorePolicy.h"
#import "DTGLogger.h"
#import "DTGPolicyEventLog.h"

#include <bsm/libbsm.h>

@interface DTGGuardClient ()
{
    es_client_t *_es_client;
}
@end

@implementation DTGGuardClient

#pragma mark - Public method -
- (BOOL)startPolicyGuard {
    NSString *name = NSStringFromClass([self class]);

    if (_es_client) return YES;
    if (![DTGCorePolicy isEnabled:[self policyType]]) return YES;

    NSArray<NSNumber *> *eventTypes = [self eventTypes];
    if (eventTypes.count == 0) {
        DTG_LOG(DTG_LOG_LEVEL_ERROR, @"%@ has no event types", name);
        return NO;
    }

    es_new_client_result_t result = es_new_client(&_es_client, ^(es_client_t *client, const es_message_t *message) {
        [self respondMessage:message client:client];
    });
    if (result != ES_NEW_CLIENT_RESULT_SUCCESS) {
        _es_client = NULL;
        DTG_LOG(DTG_LOG_LEVEL_ERROR, @"%@ es_new_client failed: %d", name, (int)result);
        return NO;
    }

    es_event_type_t events[eventTypes.count];
    for (NSUInteger i = 0; i < eventTypes.count; i++) {
        events[i] = (es_event_type_t)eventTypes[i].unsignedIntValue;
    }
    if (es_subscribe(_es_client, events, (uint32_t)eventTypes.count) != ES_RETURN_SUCCESS) {
        DTG_LOG(DTG_LOG_LEVEL_ERROR, @"%@ es_subscribe failed", name);
        [self stopPolicyGuard];
        return NO;
    }

    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"%@ started", name);
    return YES;
}

- (void)stopPolicyGuard {
    if (!_es_client) return;

    es_unsubscribe_all(_es_client);
    es_delete_client(_es_client);
    _es_client = NULL;

    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"%@ stopped", NSStringFromClass([self class]));
}

- (NSString *)stringFromToken:(es_string_token_t)token {
    if (token.length == 0) return @"";
    return [[NSString alloc] initWithBytes:token.data length:token.length encoding:NSUTF8StringEncoding] ?: @"";
}

- (DTGPolicyEvent *)eventWithMessage:(const es_message_t *)message
                              action:(DTGPolicyAction)action
                              target:(nullable NSString *)target
                              detail:(nullable NSString *)detail {
    const es_process_t *proc = message->process;
    const struct timespec ts = message->time;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:(NSTimeInterval)ts.tv_sec + (NSTimeInterval)ts.tv_nsec / NSEC_PER_SEC];
    
    NSString *procPath = [self stringFromToken:proc->executable->path];
    NSString *procSigningId = [self stringFromToken:proc->signing_id];
    NSString *procTeamId = [self stringFromToken:proc->team_id];
    
    if (procTeamId.length == 0) procTeamId = nil;
    
    DTGPolicyEvent *policyEvent = [[DTGPolicyEvent alloc] initWithTimestamp:date
                                                          policyType:[self policyType]
                                                          action:action
                                                          esEventType:message->event_type
                                                          processPath:procPath
                                                          signingId:procSigningId
                                                          teamId:procTeamId
                                                          pid:audit_token_to_pid(proc->audit_token)
                                                          uid:audit_token_to_euid(proc->audit_token)
                                                          userName:nil target:target detail:detail];
    
    return policyEvent;
}

- (void)recordEvent:(DTGPolicyEvent *)event {
    [DTGPolicyEventLog appendEvent:event];
}

#pragma mark - Override method -
- (DTGPolicyType)policyType {
    [self doesNotRecognizeSelector:_cmd];
    return (DTGPolicyType)-1;
}

- (NSArray<NSNumber *> *)eventTypes {
    [self doesNotRecognizeSelector:_cmd];
    return @[];
}

- (BOOL)shouldAllowMessage:(const es_message_t *)message {
    return YES;
}

- (void)didReceiveNotifyMessage:(const es_message_t *)message {
}

- (nullable NSString *)targetForMessage:(const es_message_t *)message {
    return nil;
}

#pragma mark - Private method -
- (void)respondMessage:(const es_message_t *)message client:(es_client_t *)client {
    if (message->action_type == ES_ACTION_TYPE_NOTIFY) {
        [self didReceiveNotifyMessage:message];
        return;
    }

    BOOL allow = [self shouldAllowMessage:message];

    // AUTH_OPEN만 허용/거부 값이 아니라 허용할 열기 플래그로 응답한다.
    if (message->event_type == ES_EVENT_TYPE_AUTH_OPEN) {
        es_respond_flags_result(client, message, allow ? UINT32_MAX : 0, false);
    } else {
        es_respond_auth_result(client, message, allow ? ES_AUTH_RESULT_ALLOW : ES_AUTH_RESULT_DENY, false);
    }
    
    if (allow) return;
    
    NSString *target = [self targetForMessage:message];
    [self recordEvent:[self eventWithMessage:message action:DTG_POLICY_ACTION_BLOCK target:target detail:nil]];
}

@end
