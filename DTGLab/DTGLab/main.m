//
//  main.m
//  DTGLab
//
//  Created by devtang on 12/9/26.
//

#import <Cocoa/Cocoa.h>
#import "DTGLogger.h"
#import "DTGCorePolicy.h"
#import "DTGGuardExternalVolume.h"
#import "DTGGuardScreenCapture.h"

static DTGGuardExternalVolume *g_volume_guard = nil;
static DTGGuardScreenCapture *g_capture_guard = nil;

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        [DTGLogger initializeWithFileOutput:YES];
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_EXTERNAL_VOLUME];
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_SCREEN_CAPTURE];
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_WATERMARK];
        
        g_volume_guard = [[DTGGuardExternalVolume alloc] init];
        g_capture_guard = [[DTGGuardScreenCapture alloc] init];
        
        if (![g_volume_guard startPolicyGuard]) {
            [DTGLog close];
            return 1;
        }
        
        if (![g_capture_guard startPolicyGuard]) {
            [DTGLog close];
            return 1;
        }
    }
    return NSApplicationMain(argc, argv);
}
