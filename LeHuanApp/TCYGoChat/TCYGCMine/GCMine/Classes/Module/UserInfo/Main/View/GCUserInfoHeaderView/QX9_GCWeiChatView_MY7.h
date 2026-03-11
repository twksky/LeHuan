//
//  QX9_GCWeiChatView_MY7.h
//  GCMine
//
//  Created by Apple on 2023/5/9.
//

#import <UIKit/UIKit.h>
#import "GCUserModel.h"

NS_ASSUME_NONNULL_BEGIN

// 自己还是or 其他详情
typedef NS_ENUM(NSUInteger, GCWeiChatViewType) {
    GCWeiChatViewType_Mine = 0,        // 自己
    GCOnlineLabelViewStyle_Other = 1,       ///其他
};

@interface QX9_GCWeiChatView_MY7 : UIView


- (void)uptateOtherUser:(GCUserModel *)model;

- (void)showEidtWeChatView;

//@property (nonatomic, assign)int64_t targetId;
//@property (nonatomic, strong)NSString *userAvatar;

@end

NS_ASSUME_NONNULL_END
