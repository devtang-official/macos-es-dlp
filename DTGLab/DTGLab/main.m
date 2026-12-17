//
//  main.m
//  DTGLab
//
//  Created by devtang on 12/9/26.
//

#import <Cocoa/Cocoa.h>
#import "DTGLogger.h"
#import "DTGPolicyEventLog.h"

#import "DTGCorePolicy.h"
#import "DTGGuardExternalVolume.h"
#import "DTGGuardScreenCapture.h"
#import "DTGGuardAirDrop.h"

static DTGGuardExternalVolume *g_volume_guard = nil;
static DTGGuardScreenCapture *g_capture_guard = nil;
static DTGGuardAirDrop *g_airdrop_guard = nil;

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        [DTGLogger initializeWithFileOutput:YES];
    
        if (![DTGPolicyEventLog openAtPath:DTG_POLICY_EVENT_LOG_PATH]) {
            DTG_LOG(DTG_LOG_LEVEL_ERROR, @"DTG policy event log open failed.");
        }
        
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_EXTERNAL_VOLUME];
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_SCREEN_CAPTURE];
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_WATERMARK];
        [DTGCorePolicy setEnabled:YES forPolicy:DTG_POLICY_AIRDROP];
        
        g_volume_guard = [[DTGGuardExternalVolume alloc] init];
        g_capture_guard = [[DTGGuardScreenCapture alloc] init];
        g_airdrop_guard = [[DTGGuardAirDrop alloc] init];
        
        if (![g_volume_guard startPolicyGuard]) {
            [DTGLog close];
            [DTGPolicyEventLog close];
            return 1;
        }
        
        if (![g_capture_guard startPolicyGuard]) {
            [DTGLog close];
            [DTGPolicyEventLog close];
            return 1;
        }
        
        if (![g_airdrop_guard startPolicyGuard]) {
            [DTGLog close];
            [DTGPolicyEventLog close];
            return 1;
        }
        
    }
    return NSApplicationMain(argc, argv);
}
