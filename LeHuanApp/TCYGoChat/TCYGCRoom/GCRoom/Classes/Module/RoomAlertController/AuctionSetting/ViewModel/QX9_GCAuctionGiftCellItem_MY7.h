//
//  GCAuctionGiftCellItem.h
//  GCRoom
//
//  Created by HuanZheng on 2022/6/21.
//
// GCAuctionCell viewModel

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionGiftCellItem_MY7 : NSObject
//图标
@property (nonatomic, copy) NSString *iconUrl;
//名称
@property (nonatomic, copy) NSString *name;
//金币
@property (nonatomic, copy) NSString *coinNum;
//是否选择
@property (nonatomic, assign) BOOL isSelected;

//点击回调
@property (nonatomic, copy) void(^didSelectHandler)(QX9_GCAuctionGiftCellItem_MY7 *item);
@end

NS_ASSUME_NONNULL_END
