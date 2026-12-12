//
//  AppDelegate.m
//  DTGLab
//
//  Created by devtang on 12/9/26.
//

#import "AppDelegate.h"
#import "DTGSessionWatermark.h"

@interface AppDelegate ()
{
    DTGSessionWatermark *_watermark;
}
@property (strong) IBOutlet NSWindow *window;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
//    _watermark = [[DTGSessionWatermark alloc] init];
//    [_watermark setWatermarkText:@"워터마크 테스트"];
//    
//    DTGWatermarkStyle waterMarkStyle;
//    waterMarkStyle.fontSize = 10;
//    waterMarkStyle.angle = 10;
//    waterMarkStyle.spacing = 10;
//    waterMarkStyle.opacity = 1;
//    
//    [_watermark setWatermarkStyle:waterMarkStyle];
//    [_watermark showWatermark];
}


- (void)applicationWillTerminate:(NSNotification *)aNotification {
    // Insert code here to tear down your application
}


- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app {
    return YES;
}


@end
