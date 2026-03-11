//
//  GCMessageStyle.h
//  GCPublic
//
//  Created by alfie on 2022/1/26.
//
//  消息Cell的UI管理

#import <Foundation/Foundation.h>
@class GCMessage;

@interface TCYGCMessageStyle : NSObject

/// 构造方法
+ (instancetype)styleWithMsg:(GCMessage *)msg;

/** 获取对应Cell的类名 */
@property (nonatomic, copy) NSString             *cellClassName;

/** 聊天cell高度 */
@property (nonatomic, assign) CGFloat            cell_H;

/** box容器宽度，如果不计算则自适应宽度 */
@property (nonatomic, assign) CGFloat            box_W;

/** cell内容宽度，部分消息有 */
@property (nonatomic, assign) CGFloat            content_W;

/** 昵称高度（群聊需要) */
@property (nonatomic, assign) CGFloat            nickName_H;

/** 图片消息的Size */
@property (nonatomic, assign) CGSize             image_size;

/** 视频消息的Size */
@property (nonatomic, assign) CGSize             video_size;

/** 语聊房cell高度 */
@property (nonatomic, assign) CGFloat            roomCell_H;

/** 语聊房cell内容高度 */
@property (nonatomic, assign) CGFloat            content_H;

/** 语聊用户信息宽度 */
@property (nonatomic, assign) CGFloat            roomUser_W;

/** 语聊房消息是否展示用户信息 */
@property (nonatomic, assign) BOOL               room_showUserInfo;


@property (nonatomic, assign) CGFloat            rtc_contentH;
/** 语聊房消息气泡 */
//@property (nonatomic, strong) UIImage            *bubbleImage;


/// 是否展示底部
- (BOOL)showBottom;

/// 时间文本的高度
+ (CGFloat)time_H;

/// Cell之间的距离
+ (CGFloat)cell_space_H;

/// 语聊房文本字体
+ (UIFont *)room_font;

@end


