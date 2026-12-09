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
};

// 정책을 추가하면 마지막 항목 이름으로 바꾼다.
enum { DTG_POLICY_COUNT = DTG_POLICY_WATERMARK + 1 };
