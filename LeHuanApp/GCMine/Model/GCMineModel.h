//
//  GCMineModel.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#import <Foundation/Foundation.h>

///视频秀审核状态
typedef NS_ENUM(NSInteger,GCVideoShowStatus)
{
    GCVideoShowStatus_Approved = 1,     /// 正常
    GCVideoShowStatus_Review = 2, ///<审核中
    GCVideoShowStatus_Reject = 3, ///<审核不通过
};

@class QX9_GCVideoShowModel_MY7;



@interface QX9_GCReqPublishVideoModelModel_MY7 : NSObject

@property (nonatomic, strong)UIImage *coverImage; // 视频封面图片
@property (nonatomic, strong)UIImage *customCoverImage; // 自定义封面图片

@property (nonatomic, strong)NSString *sectionTitle;
@property (nonatomic, strong)NSString *sectionDes;

@property (nonatomic, strong)QX9_GCVideoShowModel_MY7 *videoInfo;

@end


@interface QX9_GCVideoShowModel_MY7 : NSObject

// 审核的链接
@property (nonatomic, copy)NSString *videoUrl;

// 视频封面
@property (nonatomic, copy)NSString *videoPic;

// 审核状态
@property (nonatomic, assign)GCVideoShowStatus status;

// 视频范例
@property (nonatomic, copy)NSString* videoCase;
//图片范例

@property (nonatomic, copy)NSString* photoCase;

// 展示效果范例
@property (nonatomic, copy)NSString* effectCase;

@end




@interface QX9_GCMineVoiceSignStatusModel_MY7 : NSObject
/** 语音签名状态 */
@property (nonatomic, assign) GCVoiceSignRecordStatusType status;
/** 提示信息 */
@property (nonatomic, strong) NSString *msg;
@end



/** 数据类型 */
typedef NS_ENUM(NSUInteger, GCEditInfoItemType) {
    GCEditInfoItemTypeHeaderImage = 0,// 头像
    GCEditInfoItemTypeVoiceSign,// 语音签名
    GCEditInfoItemTypeBaseInfo,// 基础资料
    GCEditInfoItemTypeNickname,// 昵称
    GCEditInfoItemTypeSex,// 性别
    GCEditInfoItemTypeQRCode,// 二维码
    GCEditInfoItemTypeBirthday,// 生日
    GCEditInfoItemTypeLocation,// 所在地
    GCEditInfoItemTypeHeight,// 身高
    GCEditInfoItemTypeEmotionalStatus,// 情感状态
    GCEditInfoItemTypeEducation,// 学历
    GCEditInfoItemTypeIncome,// 年收入
    GCEditInfoItemTypeProfession,// 职业
    GCEditInfoItemTypeSign,// 个性签名
    GCEditInfoItemTypeMoreInfo,// 更多资料
    GCEditInfoItemTypeSchool,// 毕业院校
    GCEditInfoItemTypeWeight,// 体重
    GCEditInfoItemTypeHometown,// 家乡
    GCEditInfoItemTypeHousingStatus,// 居住情况
    GCEditInfoItemTypeBuyHouse,// 是否购房
    GCEditInfoItemTypeBuyCar,// 是否购车
    GCEditInfoItemTypeIntroduce,// 自我介绍
    GCEditInfoItemTypeLabel,// 我的标签
    GCEditInfoItemTypePhone,// 手机号
};

@interface QX9_GCEditInfoItemModel_MY7 : NSObject
/** 数据类型 */
@property (nonatomic, assign) GCEditInfoItemType itemType;
/** 主标题 */
@property (nonatomic, strong) NSString *mainTitle;
/** 副标题 */
@property (nonatomic, strong) NSString *subTitle;
/** 是否隐藏箭头，默认显示 */
@property (nonatomic, assign) BOOL isHideArrow;
/** 是否显示分割线，默认显示 */
@property (nonatomic, assign) BOOL isHideLine;
/** 是否未完善对应数据 */
@property (nonatomic, assign) BOOL isUnFinish;

/* 是否审核中 (头像、语音签名、自我介绍 有审核状态) */
@property(nonatomic,assign)BOOL isReview;

/** 头像地址 */
@property (nonatomic, strong) NSString *avatar;
/// 语音时长
@property (nonatomic, assign) int32_t voiceLen;
/** 语音签名 */
@property (nonatomic, copy) NSString *voiceSignature;
/** 奖励 （头像：上传本人头像+x金币/元
 语音签名：录制语音签名+x金币/元;
 基本资料：完善基本资料+x金币/元;
 自我介绍：完善自我介绍+x金币/元;
*/
@property (nonatomic, strong) NSString *award;
/** 标签 */
@property (nonatomic, strong) id labelModel;
/** 描述（例如：个性签名，自我介绍，我的标签） */
@property (nonatomic, strong) NSString *desc;

/* 自我介绍默认文本 */
@property(nonatomic,strong)NSString *introduceDefString;

// 0 不需要设置 1 上圆角  2下圆角
@property (nonatomic, assign) NSInteger cornerType;
@end



@interface QX9_GCEditInfoPickerviewModel_MY7 : NSObject
/** 数据源 */
@property (nonatomic, strong) NSMutableArray *dataSourceArr;
/** 选中的数据 */
@property (nonatomic, strong) NSString *selectString;
@end



@class AFPlayerView;

@interface GCVideoRecommendModel : NSObject

/** 视频封面 */
@property (nonatomic, copy) NSString            *cover;

/** 视频地址 */
@property (nonatomic, copy) NSString            *url;

/** 时长 */
@property (nonatomic, assign) int64_t           duration;

/** 宽度 */
@property (nonatomic, assign) int64_t           width;

/** 高度 */
@property (nonatomic, assign) int64_t           height;

/** 裁剪样式/填充方式 */
@property (nonatomic, assign) GCVideoClipStyle  clipStyle;

/** 视频首帧 */
@property (nonatomic, copy) NSString            *firstFrame;

/** 封面取色 */
@property (nonatomic, copy) NSString            *color;

/** 对应的视频播放模型 */
@property (nonatomic, strong) AFBrowserVideoItem   *browserItem;

/** 播放器，由于轮播图的特殊复用机制，不能在Cell上直接复用（会产生错乱），因此将播放器写到模型中 */
@property (nonatomic, strong) AFPlayerView         *playerView;

@end

@interface GCRecommendApplyModel : NSObject
//视频信息
@property (nonatomic, strong) GCVideoRecommendModel *passVideo;
//最新申请视频信息
@property (nonatomic, strong) GCVideoRecommendModel *latestApplyVideo;
//申请状态
@property (nonatomic, assign) GCApplyVideoRecommendStatus latestApplyStatus;
//启动后是否加载数据成功过
@property (nonatomic, assign) BOOL isUpdateSuccess;
@end



@interface QX9_GCAlbumPhotoModel_MY7 : NSObject
/// 排序使用
@property (nonatomic, assign) int64_t albumId;
/// 图片地址
@property (nonatomic, copy) NSString * src;
/// 是否为本人
@property (nonatomic, assign) BOOL isSelf;
/// 位置
@property (nonatomic, assign) int64_t position;

@property (nonatomic, assign) BOOL isVideo;
///状态 0：审核中 1：正常
@property (nonatomic, assign) NSInteger status;

@property (nonatomic, strong) GCVideoRecommendModel *videoInfo;

@end

@interface QX9_GCPhotoListModel_MY7 : NSObject

//是否还有数据
@property (nonatomic, assign) BOOL hasNext;
//下个请求pos
@property (nonatomic, assign) int64_t nextPos;
/// 总个数
@property (nonatomic, assign) int32_t num;
//照片列表
@property (nonatomic, copy) NSArray<QX9_GCAlbumPhotoModel_MY7 *> *list;

@end



#import "GCMineHeader.h"




@interface QX9_GCMineCellStyleItem_MY7 : NSObject
@property (nonatomic, assign)QXMineCellStyle style;
@property (nonatomic, assign)CGFloat height;
@property (nonatomic, assign)BOOL hiddenCell;
@property (nonatomic, strong)NSArray *lists;

- (CGFloat)cellHeight;
@end





@interface QX9_GCMineOperationItem_MY7 : NSObject

@property (nonatomic, strong)NSString *opName;
@property (nonatomic, strong)NSString *imgName;
@property (nonatomic, assign)GCMineOption option;
@property (nonatomic, assign)BOOL firstIndex;
@property (nonatomic ,assign)BOOL lastIndex;

@end


@interface QX9_GCMyPageModel_MY7 : NSObject

/// 好友个数
@property (nonatomic, assign) int64_t friends;

/// 关注个数
@property (nonatomic, assign) int64_t follow;

/// 粉丝数
@property (nonatomic, assign) int64_t fans;

/// 被搭讪个数
@property (nonatomic, assign) int64_t beGreet;

/// 谁看过我个数
@property (nonatomic, assign) int64_t beVisited;

/// 谁看过我头像
@property (nonatomic, copy) NSString * beVisitIcon;


@end


@interface QX9_GCVisitMeInfo_MY7 : NSObject

// 获取数量
@property (nonatomic ,assign) int64_t num;

//@property (nonatomic, copy) NSString * icon;

@property (nonatomic, strong)NSArray *icon;

@end



