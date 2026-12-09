//
//  DTGLogger.m
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import "DTGLogger.h"

DTGLogger *DTGLog = nil;

static NSString * const kDTGLogSystemDirectory = @"/Library/Logs/DTGLab";
static NSString * const kDTGLogUserDirectory   = @"Library/Logs/DTGLab";

@implementation DTGLogger {
    dispatch_queue_t _queue;
    // 아래 세 변수는 _queue 안에서만 접근한다.
    NSFileHandle *_file;
    NSString *_filePath;
    NSDateFormatter *_lineFormatter;
}

+ (void)initializeWithFileOutput:(BOOL)fileOutput {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        DTGLog = [[DTGLogger alloc] initPrivate];
    });
    [DTGLog reopenWithFileOutput:fileOutput];
}

+ (instancetype)sharedInstance {
    return DTGLog;
}

- (instancetype)initPrivate {
    self = [super init];
    if (self) {
        _queue = dispatch_queue_create("com.devtang.dtglab.logger", DISPATCH_QUEUE_SERIAL);
        _lineFormatter = [[NSDateFormatter alloc] init];
        _lineFormatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        _lineFormatter.dateFormat = @"HH:mm:ss.SSS";
    }
    return self;
}

- (void)reopenWithFileOutput:(BOOL)fileOutput {
    dispatch_sync(_queue, ^{
        [self closeFileLocked];
        if (!fileOutput) return;

        NSDateFormatter *nameFormatter = [[NSDateFormatter alloc] init];
        nameFormatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        nameFormatter.dateFormat = @"yyyy-MM-dd_HHmmss";
        NSString *fileName = [[nameFormatter stringFromDate:[NSDate date]] stringByAppendingPathExtension:@"log"];

        // root가 아니면 시스템 위치에 쓸 수 없으므로 홈 폴더로 내려간다.
        NSArray<NSString *> *directories = @[
            kDTGLogSystemDirectory,
            [NSHomeDirectory() stringByAppendingPathComponent:kDTGLogUserDirectory],
        ];
        NSFileManager *fm = [NSFileManager defaultManager];
        for (NSString *directory in directories) {
            if (![fm createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:NULL]) continue;
            NSString *path = [directory stringByAppendingPathComponent:fileName];
            if (![fm createFileAtPath:path contents:nil attributes:@{ NSFilePosixPermissions: @0644 }]) continue;
            NSFileHandle *handle = [NSFileHandle fileHandleForWritingAtPath:path];
            if (!handle) continue;
            self->_file = handle;
            self->_filePath = path;
            break;
        }
        if (!self->_file) {
            NSLog(@"[DTG] [ERROR] log file could not be created; file output is off");
        }
    });
}

- (void)logLevel:(DTGLogLevel)level write:(NSString *)format, ... {
#if !DEBUG
    if (level == DTGLogLevelDebug) return;
#endif
    // va_list는 호출한 스레드에서만 유효하므로 큐로 넘기기 전에 문자열로 만든다.
    va_list args;
    va_start(args, format);
    NSString *text = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);

    NSString *tag = @"";
    if (level == DTGLogLevelError)      tag = @"[ERROR] ";
    else if (level == DTGLogLevelDebug) tag = @"[DEBUG] ";

    NSLog(@"[DTG] %@%@", tag, text);

    NSDate *now = [NSDate date];
    dispatch_async(_queue, ^{
        if (!self->_file) return;
        NSString *line = [NSString stringWithFormat:@"%@ %@%@\n",
                          [self->_lineFormatter stringFromDate:now], tag, text];
        if (![self->_file writeData:[line dataUsingEncoding:NSUTF8StringEncoding] error:NULL]) return;
        // 오류 직후 앱이 죽어도 마지막 줄이 남아야 한다.
        if (level == DTGLogLevelError) [self->_file synchronizeAndReturnError:NULL];
    });
}

- (void)close {
    dispatch_sync(_queue, ^{
        [self closeFileLocked];
    });
}

- (void)closeFileLocked {
    if (!_file) return;
    [_file synchronizeAndReturnError:NULL];
    [_file closeAndReturnError:NULL];
    _file = nil;
    _filePath = nil;
}

- (NSString *)filePath {
    __block NSString *path;
    dispatch_sync(_queue, ^{ path = self->_filePath; });
    return path;
}

@end
