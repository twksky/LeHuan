//
//  GCPermission.m
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import "QX9_GCPermission_MY7.h"
#import <objc/runtime.h>
#import <objc/message.h>
#import "QX9_GCPermissionLocation_MY7.h"

typedef void(^completionPermissionHandler)(BOOL granted,BOOL firstTime);

@implementation QX9_GCPermission_MY7


+ (BOOL)authorizedWithType:(GCPermissionType)type
{
    SEL sel = NSSelectorFromString(@"authorized");
    
    NSString *strClass = nil;
    switch (type) {
        case GCPermissionType_Location:{
            BOOL authorized = [QX9_GCPermissionLocation_MY7 authorized];
            return authorized;
//            strClass = @"QX9_GCPermissionLocation_MY7";
        }
            break;
        case GCPermissionType_Camera:
            strClass = @"QX9_GCPermissionCamera_MY7";
            break;
        case GCPermissionType_Photos:
            strClass = @"QX9_GCPermissionPhotos_MY7";
            break;
        case GCPermissionType_Microphone:
            strClass = @"QX9_GCPermissionMicro_MY7";
            break;
        case GCPermissionType_Push:
            strClass = @"QX9_GCPermissionPush_MY7";
            break;
        case GCPermissionType_MediaLibrary:
            strClass = @"QX9_GCPermissionMediaLibrary_MY7";
            break;
        case GCPermissionType_Tracking:
            strClass = @"QX9_GCPermissionTracking_MY7";
            break;
//        case GCPermissionType_Contacts:
//            strClass = @"GCPermissionContacts";
//            break;
//        case GCPermissionType_Reminders:
//            strClass = @"GCPermissionReminders";
//            break;
//        case GCPermissionType_Calendar:
//            strClass = @"GCPermissionCalendar";
//            break;
//        case GCPermissionType_Health:
//            strClass = @"GCPermissionHealth";
//            break;
//        case GCPermissionType_DataNetwork:
//            break;
        default:
            break;
    }
    
    if (strClass) {
        BOOL ret  = ((BOOL *(*)(id,SEL))objc_msgSend)(NSClassFromString(strClass), sel);
        return ret;
    }
    
    return NO;
}

+ (int)authorizationStatusWithType:(GCPermissionType)type {
    SEL sel = NSSelectorFromString(@"authorizationStatus");
    
    NSString *strClass = nil;
    switch (type) {
        case GCPermissionType_Location:
            strClass = @"QX9_GCPermissionLocation_MY7";
            break;
        case GCPermissionType_Camera:
            strClass = @"QX9_GCPermissionCamera_MY7";
            break;
        case GCPermissionType_Photos:
            strClass = @"QX9_GCPermissionPhotos_MY7";
            break;
        case GCPermissionType_Microphone:
            strClass = @"QX9_GCPermissionMicro_MY7";
            break;
        case GCPermissionType_Push:
            strClass = @"QX9_GCPermissionPush_MY7";
            break;
        case GCPermissionType_MediaLibrary:
            strClass = @"QX9_GCPermissionMediaLibrary_MY7";
            break;
        case GCPermissionType_Tracking:
            strClass = @"QX9_GCPermissionTracking_MY7";
            break;
//        case GCPermissionType_Contacts:
//            strClass = @"GCPermissionContacts";
//            break;
//        case GCPermissionType_Reminders:
//            strClass = @"GCPermissionReminders";
//            break;
//        case GCPermissionType_Calendar:
//            strClass = @"GCPermissionCalendar";
//            break;
//        case GCPermissionType_Health:
//            strClass = @"GCPermissionHealth";
//            break;
//        case GCPermissionType_DataNetwork:
//            break;
        default:
            break;
    }
    
    if (strClass) {
        int ret  = ((int *(*)(id,SEL))objc_msgSend)( NSClassFromString(strClass), sel);
        return ret;
    }
    
    return 0;
}

+ (void)authorizeWithType:(GCPermissionType)type completion:(void(^)(BOOL granted,BOOL firstTime))completion
{
    NSString *strClass = nil;
    switch (type) {
        case GCPermissionType_Location:
            strClass = @"QX9_GCPermissionLocation_MY7";
            break;
        case GCPermissionType_Camera:
            strClass = @"QX9_GCPermissionCamera_MY7";
            break;
        case GCPermissionType_Photos:
            strClass = @"QX9_GCPermissionPhotos_MY7";
            break;
        case GCPermissionType_Microphone:
            strClass = @"QX9_GCPermissionMicro_MY7";
            break;
        case GCPermissionType_Push:
            strClass = @"QX9_GCPermissionPush_MY7";
            break;
        case GCPermissionType_MediaLibrary:
            strClass = @"QX9_GCPermissionMediaLibrary_MY7";
            break;
        case GCPermissionType_Tracking:
            strClass = @"QX9_GCPermissionTracking_MY7";
            break;
//        case GCPermissionType_Bluetooth:
//            strClass = @"GCPermissionBluetooth";
//            break;
//        case GCPermissionType_Contacts:
//            strClass = @"GCPermissionContacts";
//            break;
//        case GCPermissionType_Reminders:
//            strClass = @"GCPermissionReminders";
//            break;
//        case GCPermissionType_Calendar:
//             strClass = @"GCPermissionCalendar";
//            break;
//        case GCPermissionType_DataNetwork:
//            strClass = @"GCPermissionData";
//            break;
//        case GCPermissionType_Health:
//            strClass = @"GCPermissionHealth";
//            break;
        default:
            break;
    }
    
    if (strClass)
    {
        SEL sel = NSSelectorFromString(@"authorizeWithCompletion:");
        ((void(*)(id,SEL, completionPermissionHandler))objc_msgSend)(NSClassFromString(strClass),sel, completion);
    }
}


@end
