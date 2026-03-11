//
//  GCEditInfoItemModel.h
//  AFBrowser
//
//  Created by pst on 2022/1/27.
//
//  编辑资料model
#import <Foundation/Foundation.h>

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
 语音签名：录制语音签名+x金币/元；
 基本资料：完善基本资料+x金币/元；
 自我介绍：完善自我介绍+x金币/元；
*/
@property (nonatomic, strong) NSString *award;
/** 标签 */
@property (nonatomic, strong) id labelModel;
/** 描述（例如：个性签名，自我介绍，我的标签） */
@property (nonatomic, strong) NSString *desc;

/* 自我介绍默认文本 */
@property(nonatomic,strong)NSString *introduceDefString;
@end

