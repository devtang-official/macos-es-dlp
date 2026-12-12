//
//  DTGSessionWatermark.h
//  DTGLab
//
//  Created by devtang on 12/12/26.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

typedef struct {
    CGFloat opacity;
    CGFloat angle;
    CGFloat fontSize;
    CGFloat spacing;
} DTGWatermarkStyle;

// 모든 함수는 메인 스레드에서 부른다.
@interface DTGSessionWatermark : NSObject

#pragma mark - Public method -
// 표시 중에는 바꿀 수 없다. hideWatermark 후에 설정한다.
- (void)setWatermarkText:(NSString *)text;
- (void)setWatermarkStyle:(DTGWatermarkStyle)style;

- (void)showWatermark;
- (void)hideWatermark;

@end

NS_ASSUME_NONNULL_END
