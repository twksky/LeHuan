//
//  GCShitiGiftCell.h
//  GCGift
//
//  Created by twksky on 2025/11/10.
//

#import <UIKit/UIKit.h>
#import "QX9_GCHotChatGiftViewModel_MY7.h"//GCShiwuGiftModel

NS_ASSUME_NONNULL_BEGIN

/// 实物礼品Cell类型
typedef NS_ENUM(NSInteger, GCShitiGiftCellType) {
    GCShitiGiftCellTypeReceived = 0,  // 我收到的
    GCShitiGiftCellTypeSent = 1        // 我赠送的
};

@class GCShitiGiftCell;

/// Cell代理协议
@protocol GCShitiGiftCellDelegate <NSObject>

@optional
/// 点击发送消息按钮
- (void)shitiGiftCellDidTapSendMessage:(GCShitiGiftCell *)cell;
/// 点击上传返图按钮
- (void)shitiGiftCellDidTapUploadImage:(GCShitiGiftCell *)cell;
/// 点击联系客服兑换按钮
- (void)shitiGiftCellDidTapContactService:(GCShitiGiftCell *)cell;

@end

@interface GCShitiGiftCell : UITableViewCell

/// 代理
@property (nonatomic, weak) id<GCShitiGiftCellDelegate> delegate;

@property (nonatomic, strong) GCShiwuGiftModel *model;

@property (nonatomic, assign) GCShitiGiftCellType type;

@end

NS_ASSUME_NONNULL_END
