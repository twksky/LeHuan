//
//  GCGiftWallCellItem.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/22.
//
//礼物墙cellItem

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftWallCellItem_MY7 : NSObject
//礼物图片
@property (nonatomic, copy) NSString *iconUrl;
//名字
@property (nonatomic, copy) NSString *name;
//个数
@property (nonatomic, copy) NSString *countStr;
//点击事件
@property (nonatomic, copy) void(^clickHanlder)(void);

@end

NS_ASSUME_NONNULL_END
