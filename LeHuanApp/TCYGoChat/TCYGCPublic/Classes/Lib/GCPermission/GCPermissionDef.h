//
//  GCPermissionDef.h
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#ifndef GCPermissionDef_h
#define GCPermissionDef_h


#ifndef __IPHONE_14_0
    #define __IPHONE_14_0    140000
#endif


typedef NS_ENUM(NSInteger,GCPermissionType)
{
    GCPermissionType_Location,      ///<位置
    GCPermissionType_Camera,        ///<相机 📷
    GCPermissionType_Photos,        ///<相册
    GCPermissionType_Push,          ///<推送
    GCPermissionType_Microphone,    ///<麦克风 🎤
    GCPermissionType_MediaLibrary,  ///<媒体库 Media& Apple music
    GCPermissionType_Tracking,      ///<广告追踪

    ///下面现没用
//    GCPermissionType_Network,       ///<网络
//    GCPermissionType_Contacts,      ///<通讯录
//    GCPermissionType_Reminders,     ///<提醒 ⏰
//    GCPermissionType_Calendar,      ///<日历 📅
//    GCPermissionType_Health,        ///<健康
//    GCPermissionType_Bluetooth,     ///<蓝牙
};

/** 同系统  PHAuthorizationStatus*/
typedef NS_ENUM(NSUInteger, GCPermissionPhotoAuthStatus) {
    GCPermissionPhotoAuthStatus_NotDetermined,
    GCPermissionPhotoAuthStatus_Restricted,
    GCPermissionPhotoAuthStatus_Denied,
    GCPermissionPhotoAuthStatus_Authorized,
    GCPermissionPhotoAuthStatus_limited,
};


/**
 AVAudioSessionRecordPermissionUndetermined = 'undt',
 AVAudioSessionRecordPermissionDenied = 'deny',
 AVAudioSessionRecordPermissionGranted = 'grnt'
 */
typedef NS_ENUM(NSUInteger, GCPermissionAudioRecordStatus) {
    GCPermissionAudioRecordStatus_Undetermined,
    GCPermissionAudioRecordStatus_Denied,
    GCPermissionAudioRecordStatus_Granted,
};

///同 UNAuthorizationStatus
typedef NS_ENUM(NSInteger, GCPermissionPushStatus) {
    GCPermissionPushStatus_NotDetermined = 0,   ///< 权限未确定
    GCPermissionPushStatus_Denied,              ///<没有权限
    GCPermissionPushStatus_Authorized,          ///<权限已经获取
    GCPermissionPushStatus_Provisional,         ///<权限已经获取:不影响用户操作的通知权限
    GCPermissionPushStatusEphemeral,            ///<clips权限临时权限已获取
};

///同 MPMediaLibraryAuthorizationStatus
typedef NS_ENUM(NSInteger, GCPermissionMediaStatus) {
    GCPermissionMediaStatus_NotDetermined = 0,
    GCPermissionMediaStatus_Denied,
    GCPermissionMediaStatus_Restricted,
    GCPermissionMediaStatus_Authorized,
};


#endif /* GCPermissionDef_h */
