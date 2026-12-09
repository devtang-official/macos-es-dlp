//
//  main.m
//  DTGLab
//
//  Created by devtang on 12/9/26.
//

#import <Cocoa/Cocoa.h>
#import <EndpointSecurity/EndpointSecurity.h>
#import "DTGLogger.h"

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

        es_new_client_result_t result = es_new_client(&gClient, ^(es_client_t *client, const es_message_t *message) {
            // 구독한 이벤트가 여기로 들어온다. 지금은 구독이 없으므로 호출되지 않는다.
        });
        
        if (result != ES_NEW_CLIENT_RESULT_SUCCESS) {
            [DTGLog logLevel:DTG_LOG_LEVEL_ERROR write:@"es_new_client: %s", DTGResultName(result)];
            [DTGLog close];
            return 1;
        }
        [DTGLog logLevel:DTG_LOG_LEVEL_RELEASE write:@"es_new_client: %s", DTGResultName(result)];
    }
    return NSApplicationMain(argc, argv);
}
