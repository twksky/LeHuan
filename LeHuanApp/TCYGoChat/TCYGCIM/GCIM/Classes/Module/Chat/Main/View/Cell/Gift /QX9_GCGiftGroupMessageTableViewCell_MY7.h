//
//  GCGiftGroupMessageTableViewCell.h
//  GCIM
//
//  Created by xqh on 2022/2/28.
//
// 群聊礼物cell

#import "QX9_GCBaseMessageTableViewCell_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftGroupMessageTableViewCell_MY7 : QX9_GCBaseMessageTableViewCell_MY7

@end

@interface GCGiftGroupMessageTitleView : UIView


- (void)attachWithAvatar:(NSString *)avatar nickname:(NSString *)nickname isSender:(BOOL)isSender;

@end

NS_ASSUME_NONNULL_END
