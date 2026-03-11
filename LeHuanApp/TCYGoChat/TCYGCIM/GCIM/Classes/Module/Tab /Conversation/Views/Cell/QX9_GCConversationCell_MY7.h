//
//  GCConversationCell.h
//  GCIM
//
//  Created by 轻风 on 2022/1/17.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCConversation.h>


typedef NS_ENUM(NSUInteger, GCConversationCellRightViewType) {
    GCConversationCellRightViewTypeNone,///<空
    GCConversationCellRightViewTypeLocation,///<位置
    GCConversationCellRightViewTypeIntimacy,///<亲密度
    GCConversationCellRightViewTypeHeart,///< ♥️
    GCConversationCellRightViewTypeGroup,///<

};

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCConversationCell_MY7;
@protocol GCConversationCellDelegate <NSObject>

- (void)pressCell:(QX9_GCConversationCell_MY7 *)cell stickConversation:(GCConversation *)conversation;

- (void)pressCell:(QX9_GCConversationCell_MY7 *)cell deleteConversation:(GCConversation *)conversation;

@end

@interface QX9_GCConversationCell_MY7 : UITableViewCell

@property (nonatomic, weak) id <GCConversationCellDelegate> delegate;
@property (nonatomic, strong,readonly) GCConversation *conversation;

- (void)attachData:(GCConversation *)conversation;//之后替换model

@end

#pragma mark - 位置/亲密度/爱心
@interface GCConversationCellRightView : UIView

/// 设置展示界面
/// @param type type
/// @param desc 亲密度/地址/群人数
/// @param isMute 是否展示免打扰
- (void)viewWithType:(GCConversationCellRightViewType)type describe:(nullable NSString *)desc mute:(BOOL)isMute;

@end


NS_ASSUME_NONNULL_END
