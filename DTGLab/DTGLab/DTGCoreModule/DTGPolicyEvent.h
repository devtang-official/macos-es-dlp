//
//  DTGPolicyEvent.h
//  DTGLab
//
//  Created by devtang on 12/17/26.
//

#import <Foundation/Foundation.h>
#import "DTGTypes.h"

NS_ASSUME_NONNULL_BEGIN

// 정책이 작동한 기록 한 건. ES에 의존하지 않도록 Foundation 타입만 쓴다.
@interface DTGPolicyEvent : NSObject <NSSecureCoding>

@property (readonly) NSDate *timestamp;
@property (readonly) DTGPolicyType policyType;
@property (readonly) DTGPolicyAction action;
@property (readonly) uint32_t esEventType;

@property (readonly, copy) NSString *processPath;
@property (readonly, copy) NSString *signingId;
@property (nullable, readonly, copy) NSString *teamId;
@property (readonly) pid_t pid;
@property (readonly) uid_t uid;
@property (nullable, readonly, copy) NSString *userName;

@property (nullable, readonly, copy) NSString *target;
@property (nullable, readonly, copy) NSString *detail;

- (instancetype)initWithTimestamp:(NSDate *)timestamp
                       policyType:(DTGPolicyType)policyType
                           action:(DTGPolicyAction)action
                      esEventType:(uint32_t)esEventType
                      processPath:(NSString *)processPath
                        signingId:(NSString *)signingId
                           teamId:(nullable NSString *)teamId
                              pid:(pid_t)pid
                              uid:(uid_t)uid
                         userName:(nullable NSString *)userName
                           target:(nullable NSString *)target
                           detail:(nullable NSString *)detail NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
