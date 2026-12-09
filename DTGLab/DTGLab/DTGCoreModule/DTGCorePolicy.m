//
//  DTGCorePolicy.m
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import "DTGCorePolicy.h"

static BOOL g_enabled[DTG_POLICY_COUNT];

@implementation DTGCorePolicy

#pragma mark - Class method -
+ (BOOL)isEnabled:(DTGPolicyType)policy {
    if (policy < 0 || policy >= DTG_POLICY_COUNT) return NO;
    return g_enabled[policy];
}

+ (void)setEnabled:(BOOL)enabled forPolicy:(DTGPolicyType)policy {
    if (policy < 0 || policy >= DTG_POLICY_COUNT) return;
    g_enabled[policy] = enabled;
}

@end
