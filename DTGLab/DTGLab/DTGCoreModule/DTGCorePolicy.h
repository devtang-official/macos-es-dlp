//
//  DTGCorePolicy.h
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import <Foundation/Foundation.h>
#import "DTGTypes.h"

NS_ASSUME_NONNULL_BEGIN

@interface DTGCorePolicy : NSObject

#pragma mark - Class method -
+ (BOOL)isEnabled:(DTGPolicyType)policy;
+ (void)setEnabled:(BOOL)enabled forPolicy:(DTGPolicyType)policy;

@end

NS_ASSUME_NONNULL_END
