//
//  MWAmrRecordDefines.h
//  MWAmrRecord
//
//  Created by MOiMac on 2021/4/30.
//

#ifndef MWAmrRecordDefines_h
#define MWAmrRecordDefines_h


#define kChildPath @"MWAmrRecord/Voice"


typedef NS_ENUM(NSUInteger, MWAmrRecordErrorCode) {
    ///config未配置
    MWAmrRecordErrorCode_configNoSet = 100,
    ///录音初始化失败
    MWAmrRecordErrorCode_initRecorderFail,
    ///录制失败，结束或中断
    MWAmrRecordErrorCode_finishRecorderFail,
    ///中断
    MWAmrRecordErrorCode_interruption,
    ///录音权限拒绝
    MWAmrRecordErrorCode_permissionDenied,
    ///录音权限未开启
    MWAmrRecordErrorCode_permissionUndetermined,
};

typedef NS_ENUM(NSUInteger, MWAmrRecordFinishErrorCode) {
    MWAmrRecordFinishErrorCode_Unknown,
    MWAmrRecordFinishErrorCode_TimeShort,
};

typedef NS_ENUM(NSUInteger, MWAmrRecordStopType) {
    MWAmrRecordStopType_None,
    MWAmrRecordStopType_Fail,
    MWAmrRecordStopType_Success,
    MWAmrRecordStopType_TimeShort,
};


#endif /* MWAmrRecordDefines_h */
