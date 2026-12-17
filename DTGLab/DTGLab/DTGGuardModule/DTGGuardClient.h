//
//  DTGGuardClient.h
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import <Foundation/Foundation.h>
#import <EndpointSecurity/EndpointSecurity.h>
#import "DTGTypes.h"
#import "DTGPolicyEvent.h"

NS_ASSUME_NONNULL_BEGIN

@interface DTGGuardClient : NSObject

#pragma mark - Public method -
// 담당 정책이 꺼져 있으면 아무것도 하지 않고 YES를 돌려준다.
- (BOOL)startPolicyGuard;
- (void)stopPolicyGuard;

- (DTGPolicyEvent *)eventWithMessage:(const es_message_t *)message
                              action:(DTGPolicyAction)action
                              target:(nullable NSString *)target
                              detail:(nullable NSString *)detail;

- (void)recordEvent:(DTGPolicyEvent *)event;
- (NSString *)stringFromToken:(es_string_token_t)token;

#pragma mark - Override method -
- (DTGPolicyType)policyType;
- (NSArray<NSNumber *> *)eventTypes;
// ES 핸들러 스레드에서 불린다. 그 자리에서 바로 답해야 한다.
- (BOOL)shouldAllowMessage:(const es_message_t *)message;
- (void)didReceiveNotifyMessage:(const es_message_t *)message;
- (nullable NSString *)targetForMessage:(const es_message_t *)message;

@end

NS_ASSUME_NONNULL_END
