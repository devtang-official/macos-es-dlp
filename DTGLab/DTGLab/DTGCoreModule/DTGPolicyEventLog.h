//
//  DTGPolicyEventLog.h
//  DTGLab
//
//  Created by devtang on 12/18/26.
//

#import <Foundation/Foundation.h>
#import "DTGPolicyEvent.h"

NS_ASSUME_NONNULL_BEGIN

#define DTG_POLICY_EVENT_LOG_PATH  @"/Library/Application Support/DTGLab/events.log"

@interface DTGPolicyEventLog : NSObject

#pragma mark - Class method -
+ (BOOL)openAtPath:(NSString *)path;
// 어느 스레드에서 불러도 된다. 사용자 이름 조회와 파일 쓰기는 내부 큐에서 한다.
+ (void)appendEvent:(DTGPolicyEvent *)event;
+ (void)close;

@end

NS_ASSUME_NONNULL_END
