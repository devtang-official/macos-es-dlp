//
//  main.m
//  DTGLab
//
//  Created by devtang on 12/9/26.
//

#import <Cocoa/Cocoa.h>
#import <EndpointSecurity/EndpointSecurity.h>
#import "DTGLogger.h"
#import "DTGCorePolicy.h"
#import "DTGGuardExternalVolume.h"

static DTGGuardExternalVolume *g_volume_guard = nil;
static es_client_t *gClient = NULL;

static const char *DTGResultName(es_new_client_result_t r) {
    switch (r) {
        case ES_NEW_CLIENT_RESULT_SUCCESS:              return "SUCCESS";
        case ES_NEW_CLIENT_RESULT_ERR_INVALID_ARGUMENT: return "ERR_INVALID_ARGUMENT";
        case ES_NEW_CLIENT_RESULT_ERR_INTERNAL:         return "ERR_INTERNAL";
        case ES_NEW_CLIENT_RESULT_ERR_NOT_ENTITLED:     return "ERR_NOT_ENTITLED";
        case ES_NEW_CLIENT_RESULT_ERR_NOT_PERMITTED:    return "ERR_NOT_PERMITTED";
        case ES_NEW_CLIENT_RESULT_ERR_NOT_PRIVILEGED:   return "ERR_NOT_PRIVILEGED";
        case ES_NEW_CLIENT_RESULT_ERR_TOO_MANY_CLIENTS: return "ERR_TOO_MANY_CLIENTS";
        default:                                        return "UNKNOWN";
    }
}

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        [DTGLogger initializeWithFileOutput:YES];
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_EXTERNAL_VOLUME];
        
        g_volume_guard = [[DTGGuardExternalVolume alloc] init];
        if (![g_volume_guard startPolicyGuard]) {
            [DTGLog close];
            return 1;
        }
    }
    return NSApplicationMain(argc, argv);
}
