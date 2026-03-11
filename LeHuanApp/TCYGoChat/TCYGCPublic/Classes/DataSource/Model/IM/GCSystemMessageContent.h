//
//  GCSystemMessageContent.h
//  GCPublic
//
//  Created by alfie on 2022/2/18.
//
//  处理系统消息

#import "GCMessageContent.h"
#import <YYText/YYText.h>
#import "GCDefines_Enum.h"
#import "QX9_GCCommomMomentModel_MY7.h"

@class  GCServiceTipMessageModel, GCRecallMessageContent,GCSystem1000TipMessageContent;


#pragma mark - 🌺🌺系统消息Content基类
@interface GCSystemMessageContent : GCMessageContent 

/** 提示文本内容 */
@property (nonatomic, copy) NSString                   *text;

/** 提示富文本 */
@property (nonatomic, copy) NSMutableAttributedString  *attributeText;

/** 关联的消息Id（如撤回消息的id） */
@property (nonatomic, assign) int64_t                  relationMsgId;

/** 系统消息类型 */
@property (nonatomic, assign) GCSystemContentType      type;

/** 参数 */
@property (nonatomic, strong) NSDictionary             *payload;

///点击富文本事件
@property (nonatomic, copy) void(^tapLinkTypeAction)(GCServiceTipMessageModel *model);

/// 构造富文本，子类通过重载该方法实现各自的富文本构造
- (NSMutableAttributedString *)makeAttribute;

/*!
 * @brief 构造自定义content
 *
 * @param type 类型
 * @param payload 自定义参数
 * @return 返回 <GCSystemMessageContent> 实例
 */
+ (GCSystemMessageContent *)contentWithType:(GCSystemContentType)type payload:(NSDictionary *)payload;

/*!
 * @brief 构造撤回提示消息content
 *
 * @param relationMsgId 关联id，可空
 * @param isSender 是否发送发
 * @param editEnable 是否可编辑
 * @param recallTimestamp 撤回消息的时间
 * @return 返回 <GCSystemMessageContent> 实例
 */
+ (GCRecallMessageContent *)recallContentWithRelationMsgId:(int64_t)relationMsgId isSender:(BOOL)isSender editEnable:(BOOL)editEnable recallTimestamp:(int64_t)recallTimestamp;

/*!
 * @brief 构造撤回提示消息content
 *
 * @param text 文本内容，NSString
 * @param contentType 类型
 * @param relationMsgId 关联id，可空
 * @return 返回 <GCSystemMessageContent> 实例
 */
+ (GCSystemMessageContent *)contentWithTipText:(NSString *)text contentType:(GCSystemContentType)contentType relationMsgId:(int64_t)relationMsgId;


+ (GCSystemMessageContent *)contentWithTipsTextArray:(NSArray *)textArray;

+ (GCSystem1000TipMessageContent *)content1000WithTipsTextArray:(NSArray *)textArray;

@end


#pragma mark - 🌺🌺后端推送提示

@interface GCServiceTipMessageContent : GCSystemMessageContent

@property (nonatomic, strong) NSArray *tipsArray;

@end

/*
@interface GCIntimacyTipMessageContent : GCSystemMessageContent
@property (nonatomic, strong) NSArray *tipsArray;
@end*/

#pragma mark - 🌺🌺1000小助手系统消息
@interface GCSystem1000TipMessageContent : GCServiceTipMessageContent

@end

@interface GCServiceTipMessageModel: NSObject

///文本
@property (nonatomic, copy) NSString *text;
///跳转类型
@property (nonatomic, assign) GCSystemContentLinkType linkType;
///文本颜色
@property (nonatomic, copy) NSString *color;
///对应ID
@property (nonatomic, assign) int64_t targetId;

//
@property (nonatomic, assign) int wish_tab;
@property (nonatomic, assign) int wish_id;

+ (instancetype)modelWithText:(NSString *)text linkType:(GCSystemContentLinkType)linkType color:(NSString *)colorStr targetId:(int64_t)targetId;

@end


#pragma mark - 🌺🌺已读消息Content

@interface GCReadMessageContent : GCSystemMessageContent

/** 已读时间 */
@property (nonatomic, assign) int64_t   timestamp;

@end


#pragma mark - 🌺🌺撤回消息Content

@interface GCRecallMessageContent : GCSystemMessageContent

/** 是否自己撤回 */
@property (nonatomic, assign) BOOL    isSender;

/** 重新编辑的过期时间 */
@property (nonatomic, assign) int64_t editExpiredTimestamp;

/** 是否可以重新编辑 */
@property (nonatomic, assign) BOOL    editEnable;

@end


#pragma mark - 🌺🌺活动全服通知Content
@interface GCActivityGlobalNoticeMessageContent : GCSystemMessageContent

/** 用户昵称 */
@property (nonatomic, copy) NSString            *nickname;

/** 活动名称 */
@property (nonatomic, copy) NSString            *activityName;

/** 礼物名称 */
@property (nonatomic, copy) NSString            *giftName;

/** 礼物价值 */
@property (nonatomic, assign) int64_t           coin;

/** 是否全服通知 */
@property (nonatomic, assign) BOOL              isGlobal;

/** 礼物id */
@property (nonatomic, assign) int64_t           giftId;

@end

@interface GCMomentCardInfoMessageContent : GCSystemMessageContent

@property (nonatomic, strong)QX9_GCCommomMomentModel_MY7 *moment;


@end





