//
//  DTGTypes.h
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, DTGPolicyType) {
    DTG_POLICY_EXTERNAL_VOLUME,
    DTG_POLICY_SCREEN_CAPTURE,
    DTG_POLICY_PRINT,
    DTG_POLICY_AIRDROP,
    DTG_POLICY_WATERMARK,
    DTG_POLICY_COUNT,
};

typedef NS_ENUM(NSInteger, DTGPolicyAction) {
    DTG_POLICY_ACTION_BLOCK  = 0,
    DTG_POLICY_ACTION_DETECT = 1,
};
