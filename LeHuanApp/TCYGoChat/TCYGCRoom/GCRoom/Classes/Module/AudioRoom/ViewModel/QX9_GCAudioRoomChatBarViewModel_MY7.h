//
//  GCAudioRoomChatBarViewModel.h
//  GCRoom
//
//  Created by alfie on 2022/3/30.
//
//  语音房-ChatBar的VM

#import <Foundation/Foundation.h>

@class GCAudioRoomChatBarItemModel;

/// ChatBar状态
typedef NS_ENUM(NSUInteger, GCAudioRoomChatBarStatus) {
    GCAudioRoomChatBarStatusNormal,   ///< 键盘收起状态
    GCAudioRoomChatBarStatusKeyboard, ///< 键盘弹起，输入中状态
    GCAudioRoomChatBarStatusEmoji,    ///< 输入表情状态
};

/// item类型
typedef NS_ENUM(NSUInteger, GCAudioRoomChatBarItemType) {
    GCAudioRoomChatBarItemTypeGift, ///< 礼物
    GCAudioRoomChatBarItemTypeMute, ///< 静音控制
    GCAudioRoomChatBarItemTypeOnMicRequests,  ///< 上麦申请列表
    GCAudioRoomChatBarItemTypeMic,  ///< 上下麦
    GCAudioRoomChatBarItemTypeMore, ///< 更多
};


static CGFloat Emoji_Supplement_H  = 190;       //emoji高度

#pragma mark - 🌺🌺ChatBar的VM
@interface QX9_GCAudioRoomChatBarViewModel_MY7 : NSObject
 
/** item数据 */
@property (nonatomic, strong) NSMutableArray <GCAudioRoomChatBarItemModel *> *items;

/** 底部chatBar的高度 */
@property (nonatomic, assign) CGFloat chatBar_H;

/** 记录弹起时的输入框的高度 */
@property (nonatomic, assign) CGFloat input_H;

/** 底部内容高度 */
@property (nonatomic, assign) CGFloat supplement_H;

@end


#pragma mark - 🌺🌺ChatBar的按钮数据
@interface GCAudioRoomChatBarItemModel : NSObject

/** 类型 */
@property (nonatomic, assign) GCAudioRoomChatBarItemType type;

/** 图片 */
@property (nonatomic, strong) UIImage  *image;

/** 图片 */
@property (nonatomic, strong) UIImage  *selectedImage;

/** 标题 */
@property (nonatomic, copy) NSString   *title;

/** 标题 */
@property (nonatomic, copy) NSString   *selectedTitle;

/// 构造方法
+ (instancetype)modelWithType:(GCAudioRoomChatBarItemType)type image:(UIImage *)image selectedImage:(UIImage *)selectedImage;

@end


