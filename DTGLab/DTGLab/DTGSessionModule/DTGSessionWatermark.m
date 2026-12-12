//
//  DTGSessionWatermark.m
//  DTGLab
//
//  Created by devtang on 12/12/26.
//

#import "DTGSessionWatermark.h"
#import "DTGCorePolicy.h"
#import "DTGLogger.h"

#define DTG_WATERMARK_DEFAULT_TEXT  @"CONFIDENTIAL"

static const DTGWatermarkStyle DTG_WATERMARK_DEFAULT_STYLE = {
    .opacity = 0.15,
    .angle = 30.0,
    .fontSize = 28.0,
    .spacing = 120.0,
};

#pragma mark - DTGWatermarkView -
@interface DTGWatermarkView : NSView
{
    NSString *_text;
    DTGWatermarkStyle _style;
}
- (instancetype)initWithFrame:(NSRect)frame text:(NSString *)text style:(DTGWatermarkStyle)style;
@end

@implementation DTGWatermarkView

- (instancetype)initWithFrame:(NSRect)frame text:(NSString *)text style:(DTGWatermarkStyle)style {
    self = [super initWithFrame:frame];
    if (self) {
        _text = text;
        _style = style;
    }
    return self;
}

- (void)drawRect:(NSRect)dirtyRect {
    NSDictionary *attributes = @{
        NSFontAttributeName: [NSFont boldSystemFontOfSize:_style.fontSize],
        NSForegroundColorAttributeName: [NSColor colorWithWhite:0.5 alpha:_style.opacity],
    };
    NSSize size = [_text sizeWithAttributes:attributes];

    CGFloat step_x = size.width + _style.spacing;
    CGFloat step_y = size.height + _style.spacing;

    // 기울이면 모서리가 비므로 화면 대각선 길이만큼 넓게 그린다.
    NSRect bounds = self.bounds;
    CGFloat reach = hypot(bounds.size.width, bounds.size.height);

    NSAffineTransform *transform = [NSAffineTransform transform];
    [transform translateXBy:NSMidX(bounds) yBy:NSMidY(bounds)];
    [transform rotateByDegrees:_style.angle];
    [transform concat];

    for (CGFloat y = -reach; y < reach; y += step_y) {
        for (CGFloat x = -reach; x < reach; x += step_x) {
            [_text drawAtPoint:NSMakePoint(x, y) withAttributes:attributes];
        }
    }
}

@end

#pragma mark - DTGSessionWatermark -
@interface DTGSessionWatermark ()
{
    NSString *_text;
    DTGWatermarkStyle _style;
    // 표시 중일 때만 값이 있다.
    NSMutableArray<NSWindow *> *_windows;
}
@end

@implementation DTGSessionWatermark

- (instancetype)init {
    self = [super init];
    if (self) {
        _text = DTG_WATERMARK_DEFAULT_TEXT;
        _style = DTG_WATERMARK_DEFAULT_STYLE;
    }
    return self;
}

#pragma mark - Public method -
- (void)setWatermarkText:(NSString *)text {
    if (_windows) {
        DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"ignored while showing");
        return;
    }
    _text = text.length > 0 ? text : DTG_WATERMARK_DEFAULT_TEXT;
}

- (void)setWatermarkStyle:(DTGWatermarkStyle)style {
    if (_windows) {
        DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"ignored while showing");
        return;
    }
    _style = style;
    // 간격이 음수면 그리는 횟수가 급격히 늘어 앱이 멈춘다.
    _style.spacing = MAX(style.spacing, 0.0);
}

- (void)showWatermark {
    if (_windows) return;
    if (![DTGCorePolicy isEnabled:DTG_POLICY_WATERMARK]) {
        DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"policy disabled");
        return;
    }

    [self createWindows];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(screenParametersDidChange:)
                                                 name:NSApplicationDidChangeScreenParametersNotification
                                               object:nil];
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"shown on %lu screen(s)", (unsigned long)_windows.count);
}

- (void)hideWatermark {
    if (!_windows) return;

    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:NSApplicationDidChangeScreenParametersNotification
                                                  object:nil];
    [self removeWindows];
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"hidden");
}

#pragma mark - Private method -
- (void)createWindows {
    _windows = [NSMutableArray array];
    for (NSScreen *screen in [NSScreen screens]) {
        NSRect frame = screen.frame;
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame
                                                       styleMask:NSWindowStyleMaskBorderless
                                                         backing:NSBackingStoreBuffered
                                                           defer:NO];
        window.opaque = NO;
        window.backgroundColor = [NSColor clearColor];
        window.hasShadow = NO;
        window.ignoresMouseEvents = YES;
        window.level = NSScreenSaverWindowLevel;
        window.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces
                                  | NSWindowCollectionBehaviorStationary
                                  | NSWindowCollectionBehaviorFullScreenAuxiliary
                                  | NSWindowCollectionBehaviorIgnoresCycle;
        // sharingType은 기본값으로 둔다. 캡처에 워터마크가 함께 찍혀야 한다.
        window.contentView = [[DTGWatermarkView alloc] initWithFrame:NSMakeRect(0, 0, frame.size.width, frame.size.height)
                                                                text:_text
                                                               style:_style];
        [window orderFrontRegardless];
        [_windows addObject:window];
    }
}

- (void)removeWindows {
    for (NSWindow *window in _windows) {
        [window orderOut:nil];
    }
    _windows = nil;
}

- (void)screenParametersDidChange:(NSNotification *)notification {
    [self removeWindows];
    [self createWindows];
    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"rebuilt on %lu screen(s)", (unsigned long)_windows.count);
}

@end
