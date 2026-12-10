//
//  DTGLogger.h
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, DTGLogLevel) {
    DTG_LOG_LEVEL_DEBUG,     // 디버그 빌드에서만 기록
    DTG_LOG_LEVEL_RELEASE,
    DTG_LOG_LEVEL_ERROR,     // [ERROR]가 붙고 즉시 디스크에 반영
};

@interface DTGLogger : NSObject

#pragma mark - Class method -
// 다시 호출하면 이전 파일을 닫고 새 파일을 연다.
+ (void)initializeWithFileOutput:(BOOL)fileOutput;
+ (nullable instancetype)sharedInstance;

#pragma mark - Public method -
- (void)logLevel:(DTGLogLevel)level write:(NSString *)format, ... NS_FORMAT_FUNCTION(2,3);
- (void)close;

@property (nullable, readonly, copy) NSString *filePath;

@end

// initializeWithFileOutput: 전에는 nil이다.
extern DTGLogger * _Nullable DTGLog;

// usage..
// DTG_LOG(DTG_LOG_LEVEL_ERROR, @"my name is.. %@", name);
#define DTG_LOG(level, format, ...) \
    [DTGLog logLevel:level write:(@"%s " format), __func__, ##__VA_ARGS__]

NS_ASSUME_NONNULL_END
