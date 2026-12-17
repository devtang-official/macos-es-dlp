//
//  DTGGuardExternalVolume.m
//  DTGLab
//
//  Created by devtang on 12/10/26.
//

#import "DTGGuardExternalVolume.h"
#import "DTGLogger.h"
#import <IOKit/IOKitLib.h>
#import <IOKit/IOBSD.h>
#import <IOKit/storage/IOStorageProtocolCharacteristics.h>
#import <sys/mount.h>

@implementation DTGGuardExternalVolume

#pragma mark - Override method -
- (DTGPolicyType)policyType {
    return DTG_POLICY_EXTERNAL_VOLUME;
}

- (NSArray<NSNumber *> *)eventTypes {
    return @[@(ES_EVENT_TYPE_AUTH_MOUNT)];
}

- (BOOL)shouldAllowMessage:(const es_message_t *)message {
    const struct statfs *fs = message->event.mount.statfs;
    if (![self isExternalDevice:fs->f_mntfromname]) return YES;

    DTG_LOG(DTG_LOG_LEVEL_RELEASE, @"deny mount %s on %s", fs->f_mntfromname, fs->f_mntonname);
    return NO;
}

- (NSString *)targetForMessage:(const es_message_t *)message {
    const struct statfs *fs = message->event.mount.statfs;
    return [NSString stringWithFormat:@"%@ (%@)", @(fs->f_mntonname), @(fs->f_mntfromname)];
}

#pragma mark - Private method -
- (BOOL)isExternalDevice:(const char *)devicePath {
    // 네트워크 공유처럼 디스크 장치가 아닌 것은 대상이 아니다.
    if (strncmp(devicePath, "/dev/", 5) != 0) return NO;

    io_service_t media = IOServiceGetMatchingService(kIOMainPortDefault, IOBSDNameMatching(kIOMainPortDefault, 0, devicePath + 5));
    if (!media) return NO;

    // 볼륨에서 부모 쪽으로 올라가며 디스크가 연결된 방식을 찾는다.
    NSDictionary *protocol = CFBridgingRelease(IORegistryEntrySearchCFProperty(media, kIOServicePlane, CFSTR(kIOPropertyProtocolCharacteristicsKey), kCFAllocatorDefault, kIORegistryIterateRecursively | kIORegistryIterateParents));
    IOObjectRelease(media);

    return [protocol[@kIOPropertyPhysicalInterconnectLocationKey] isEqualToString:@kIOPropertyExternalKey];
}

@end
