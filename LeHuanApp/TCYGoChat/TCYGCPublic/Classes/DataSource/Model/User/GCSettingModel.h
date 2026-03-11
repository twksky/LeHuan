//
//  GCSettingModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/7.
//
// 设置模型

#import <Foundation/Foundation.h>

@class GCChargeSettingModel;
@class GCBeautySettingModel;
@class GCNobleSettingModel;
@class GCPrivacySettingModel;
@class GCCommonSettingModel;
@class GCNotiSettingModel;



@interface GCSettingModel : NSObject

/** 记录此次App启动是否成功获取过配置 */
@property (nonatomic, assign) BOOL               isUpdateSuccess;

/// 收费设置
@property (nonatomic, strong) GCChargeSettingModel * charge;

/// 美颜设置
@property (nonatomic, strong) GCBeautySettingModel * beauty;

/// 贵族隐私设置
@property (nonatomic, strong) GCNobleSettingModel * noble;

/// 隐私设置
@property (nonatomic, strong) GCPrivacySettingModel * privacy;

/// 通用设置
@property (nonatomic, strong) GCCommonSettingModel * common;

/// 通知设置
@property (nonatomic, strong) GCNotiSettingModel * nty;

@end


/// 收费设置
@interface GCChargeSettingModel : NSObject

/// 每条消息收费
@property (nonatomic, assign) int32_t msgCoin;
/// 接受语音
@property (nonatomic, assign) BOOL recvVoice;
/// 语音每分钟价格
@property (nonatomic, assign) int32_t voiceCoin;
/// 接受视频
@property (nonatomic, assign) BOOL recvVideo;
/// 视频每分钟价格
@property (nonatomic, assign) int32_t videoCoin;

@end

/// 美颜设置
@interface GCBeautySettingModel : NSObject
/** beauty */
@property (nonatomic, copy) NSString            *beauty;
///美白程度 1-10
@property (nonatomic, assign) int32_t white;
/// 磨皮程度 1-10
@property (nonatomic, assign) int32_t microdermabrasion;
/// 红润程度 1-10
@property (nonatomic, assign) int32_t rosy;
/// 锐化程度 1-10
@property (nonatomic, assign) int32_t sharpen;

@end


/// 贵族隐私设置
@interface GCNobleSettingModel : NSObject

/// 隐藏距离
@property (nonatomic, assign) BOOL hideDistance;
/// 隐身访问
@property (nonatomic, assign) BOOL hideVisit;
///  隐藏排行榜
@property (nonatomic, assign) BOOL hideRank;
/// 隐身进入家族
@property (nonatomic, assign) BOOL hideInFamily;
/// 房间排行榜匿名
@property (nonatomic, assign) BOOL hideLiveRank;
/// 守护者榜单隐身
@property (nonatomic, assign) BOOL hideGuardRank;

@end

/// 隐私设置
@interface GCPrivacySettingModel : NSObject

/// 隐藏守护天使
@property (nonatomic, assign) BOOL hideGuardAngel;
/// 隐藏守护者
@property (nonatomic, assign) BOOL hideGuardUser;
///  隐藏土豪与魅力值
@property (nonatomic, assign) BOOL hideWealth;
/// 隐藏勋章
@property (nonatomic, assign) BOOL hideMedal;
/// 隐藏礼物墙
@property (nonatomic, assign) BOOL hideGift;
/// 赔聊身份隐藏距离
@property (nonatomic, assign) BOOL hideDistance;

// 是否开启慢游位置
@property (nonatomic, assign) BOOL useRoamGps;


@end

/// 通用设置
@interface GCCommonSettingModel : NSObject

/// 丘比特牵线
@property (nonatomic, assign) BOOL cupid;
/// 自动播放视频
@property (nonatomic, assign) BOOL autoPlay;
/// 聊天顶部显示亲密度红心
@property (nonatomic, assign) BOOL showIntimacy;
/// 聊天顶部显示积分收益
@property (nonatomic, assign) BOOL showPoint;
/// 视频邀请
@property (nonatomic, assign) BOOL videoRecommend;


@end

/// 通知设置
@interface GCNotiSettingModel : NSObject

/// 新消息通知，控制系统推送
@property (nonatomic, assign) BOOL newMsg;
/// 顶部消息通知，控制应用内推送
@property (nonatomic, assign) BOOL topMsg;
/// 消息详情，控制系统推送
@property (nonatomic, assign) BOOL msgDetail;
/// 声音通知，控制应用内推送
@property (nonatomic, assign) BOOL voice;
/// 震动通知，控制应用内推送
@property (nonatomic, assign) BOOL shake;
/// 获得金币通知，控制应用内推送
@property (nonatomic, assign) BOOL coin;
/// 声音、视频通知
@property (nonatomic, assign) BOOL audioVideo;

/// 获取是否打开系统通知
- (BOOL)getNewMsgSwitch;

@end


// 缘分状态设置
@interface GCFateVideoSettingModel : NSObject

// 是否开启视频推荐
@property (nonatomic, assign) BOOL isOpen;


@end


