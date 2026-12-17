//
//  DTGLogger.m
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import "DTGLogger.h"

DTGLogger *DTGLog = nil;

#define DTG_LOG_SYSTEM_DIRECTORY  @"/Library/Logs/DTGLab"
#define DTG_LOG_USER_DIRECTORY    @"Library/Logs/DTGLab"

@interface DTGLogger ()
{
    dispatch_queue_t _log_queue;
    // 아래 세 변수는 _log_queue 안에서만 접근한다.
    NSFileHandle *_log_file;
    NSString *_file_path;
    NSDateFormatter *_line_formatter;
}
@end

@implementation DTGLogger

#pragma mark - Class method -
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

#pragma mark - Private method -
- (instancetype)initPrivate {
    self = [super init];
    if (self) {
        _log_queue = dispatch_queue_create("com.devtang.dtgclient.logger", DISPATCH_QUEUE_SERIAL);
        _line_formatter = [[NSDateFormatter alloc] init];
        _line_formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        _line_formatter.dateFormat = @"HH:mm:ss.SSS";
    }
    return self;
}

- (void)reopenWithFileOutput:(BOOL)fileOutput {
    dispatch_sync(_log_queue, ^{
        [self closeFileLocked];
        if (!fileOutput) return;

        NSDateFormatter *nameFormatter = [[NSDateFormatter alloc] init];
        nameFormatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        nameFormatter.dateFormat = @"yyyy-MM-dd_HHmmss";
        NSString *fileName = [[nameFormatter stringFromDate:[NSDate date]] stringByAppendingPathExtension:@"log"];

        // root가 아니면 시스템 위치에 쓸 수 없으므로 홈 폴더로 내려간다.
        NSArray<NSString *> *directories = @[
            DTG_LOG_SYSTEM_DIRECTORY,
            [NSHomeDirectory() stringByAppendingPathComponent:DTG_LOG_USER_DIRECTORY],
        ];
        NSFileManager *fm = [NSFileManager defaultManager];
        for (NSString *directory in directories) {
            if (![fm createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:NULL]) continue;
            NSString *path = [directory stringByAppendingPathComponent:fileName];
            if (![fm createFileAtPath:path contents:nil attributes:@{ NSFilePosixPermissions: @0644 }]) continue;
            NSFileHandle *handle = [NSFileHandle fileHandleForWritingAtPath:path];
            if (!handle) continue;
            self->_log_file = handle;
            self->_file_path = path;
            break;
        }
        if (!self->_log_file) {
            NSLog(@"[DTG] [ERROR] log file could not be created; file output is off");
        }
    });
}

#pragma mark - Public method -
- (void)logLevel:(DTGLogLevel)level write:(NSString *)format, ... {
#if !DEBUG
    if (level == DTG_LOG_LEVEL_DEBUG) return;
#endif
    // va_list는 호출한 스레드에서만 유효하므로 큐로 넘기기 전에 문자열로 만든다.
    va_list args;
    va_start(args, format);
    NSString *text = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);

    NSString *tag = @"";
    if (level == DTG_LOG_LEVEL_ERROR)      tag = @"[ERROR] ";
    else if (level == DTG_LOG_LEVEL_DEBUG) tag = @"[DEBUG] ";

    NSLog(@"[DTG] %@%@", tag, text);

    NSDate *now = [NSDate date];
    dispatch_async(_log_queue, ^{
        if (!self->_log_file) return;
        NSString *line = [NSString stringWithFormat:@"%@ %@%@\n",
                          [self->_line_formatter stringFromDate:now], tag, text];
        if (![self->_log_file writeData:[line dataUsingEncoding:NSUTF8StringEncoding] error:NULL]) return;
        // 오류 직후 앱이 죽어도 마지막 줄이 남아야 한다.
        if (level == DTG_LOG_LEVEL_ERROR) [self->_log_file synchronizeAndReturnError:NULL];
    });
}

- (void)close {
    dispatch_sync(_log_queue, ^{
        [self closeFileLocked];
    });
}

- (NSString *)filePath {
    __block NSString *path;
    dispatch_sync(_log_queue, ^{ path = self->_file_path; });
    return path;
}

#pragma mark - Private method -
- (void)closeFileLocked {
    if (!_log_file) return;
    [_log_file synchronizeAndReturnError:NULL];
    [_log_file closeAndReturnError:NULL];
    _log_file = nil;
    _file_path = nil;
}

@end
