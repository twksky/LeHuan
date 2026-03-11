//
//  GCShitiGiftReceiveTostView.h
//  GCGift
//
//  Created by twksky on 2025/11/10.
//

#import <UIKit/UIKit.h>
#import "TCYGCGiftModel.h"

NS_ASSUME_NONNULL_BEGIN

@class GCShitiGiftReceiveTostView;

@interface GCShitiGiftReceiveTostView : UIView

@property (nonatomic, strong) NSMutableArray<NSString *> *thanks;
@property (nonatomic, assign) NSInteger cccc;

@property (nonatomic, strong) GCGiftModel *model;
@property (nonatomic, copy) void(^okBlock)(void);

/// 显示视图
/// @param superView 父视图
- (void)showInView:(UIView *)superView;

/// 隐藏视图
- (void)dismiss;

///// 配置数据
///// @param giftName 礼品名称
///// @param giftImageUrl 礼品图片URL
///// @param price 价格
///// @param defaultMessage 默认消息
//- (void)configureWithGiftName:(NSString * _Nullable)giftName
//                  giftImageUrl:(NSString * _Nullable)giftImageUrl
//                         price:(CGFloat)price
//                 defaultMessage:(NSString * _Nullable)defaultMessage;

@end

NS_ASSUME_NONNULL_END
