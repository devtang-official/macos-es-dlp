//
//  DTGPolicyEvent.m
//  DTGLab
//
//  Created by devtang on 12/17/26.
//

#import "DTGPolicyEvent.h"

@implementation DTGPolicyEvent

#pragma mark - Initializer -
- (instancetype)initWithTimestamp:(NSDate *)timestamp
                       policyType:(DTGPolicyType)policyType
                           action:(DTGPolicyAction)action
                      esEventType:(uint32_t)esEventType
                      processPath:(NSString *)processPath
                        signingId:(NSString *)signingId
                           teamId:(NSString *)teamId
                              pid:(pid_t)pid
                              uid:(uid_t)uid
                         userName:(NSString *)userName
                           target:(NSString *)target
                           detail:(NSString *)detail {
    self = [super init];
    if (!self) return nil;

    _timestamp = timestamp;
    _policyType = policyType;
    _action = action;
    _esEventType = esEventType;
    _processPath = [processPath copy];
    _signingId = [signingId copy];
    _teamId = [teamId copy];
    _pid = pid;
    _uid = uid;
    _userName = [userName copy];
    _target = [target copy];
    _detail = [detail copy];
    return self;
}

#pragma mark - NSSecureCoding -
+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_timestamp forKey:@"timestamp"];
    [coder encodeInteger:_policyType forKey:@"policyType"];
    [coder encodeInteger:_action forKey:@"action"];
    [coder encodeInt64:_esEventType forKey:@"esEventType"];
    [coder encodeObject:_processPath forKey:@"processPath"];
    [coder encodeObject:_signingId forKey:@"signingId"];
    [coder encodeObject:_teamId forKey:@"teamId"];
    [coder encodeInt32:_pid forKey:@"pid"];
    [coder encodeInt64:_uid forKey:@"uid"];
    [coder encodeObject:_userName forKey:@"userName"];
    [coder encodeObject:_target forKey:@"target"];
    [coder encodeObject:_detail forKey:@"detail"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSDate *timestamp = [coder decodeObjectOfClass:[NSDate class] forKey:@"timestamp"];
    NSString *processPath = [coder decodeObjectOfClass:[NSString class] forKey:@"processPath"];
    NSString *signingId = [coder decodeObjectOfClass:[NSString class] forKey:@"signingId"];
    // 필수 값이 없으면 잘못된 데이터로 보고 버린다.
    if (!timestamp || !processPath || !signingId) return nil;

    return [self initWithTimestamp:timestamp
                        policyType:[coder decodeIntegerForKey:@"policyType"]
                            action:[coder decodeIntegerForKey:@"action"]
                       esEventType:(uint32_t)[coder decodeInt64ForKey:@"esEventType"]
                       processPath:processPath
                         signingId:signingId
                            teamId:[coder decodeObjectOfClass:[NSString class] forKey:@"teamId"]
                               pid:[coder decodeInt32ForKey:@"pid"]
                               uid:(uid_t)[coder decodeInt64ForKey:@"uid"]
                          userName:[coder decodeObjectOfClass:[NSString class] forKey:@"userName"]
                            target:[coder decodeObjectOfClass:[NSString class] forKey:@"target"]
                            detail:[coder decodeObjectOfClass:[NSString class] forKey:@"detail"]];
}

@end
