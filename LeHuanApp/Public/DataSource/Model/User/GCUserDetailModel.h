//
//  GCUserDetailModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/25.
//
// 用户详情

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"
#import "TAUserModel.h"

@class GCPrivacySetting;

@interface GCUserDetailModel : NSObject

@property (nonatomic, strong) TAUserModel * user; //用户信息
///对方与自己的距离,单位: km
@property (nonatomic,assign) CGFloat distance;

//收到的礼物列表,目前为占位字段
@property (nonatomic, strong) NSArray * gifts;


/// 是否关注
@property (nonatomic, assign) BOOL follow;
/// 是否关注了我
@property (nonatomic, assign) BOOL followMe;

/** 亲密度  */
@property (nonatomic, assign) int64_t intimacy;

@property (nonatomic, strong) GCUserLevelModel *intiLevel;

///  是否已拉黑
@property (nonatomic, assign) BOOL block;


/// 隐私权限
@property (nonatomic, strong) GCPrivacySetting * privacy;

// 图片
@property (nonatomic, strong) NSArray *pictures;

// 视频播放链接
@property (nonatomic, strong) NSString *videoLink;
// 视频封面
@property (nonatomic, strong) NSString *videoPhoto;

// 每分钟视频金币数量
@property (nonatomic ,assign) int32_t videoCoin;

@end

