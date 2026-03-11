//
//  GCKnapsackCell.h
//  AFBrowser
//
//  Created by Apple on 2023/3/22.
//

#import <UIKit/UIKit.h>
#import "QX9_GCKnapsackCommonModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCKnapsackCell_MY7 : UITableViewCell

- (void)updateCommonItem:(QX9_GCKnapsackCommonModel_MY7 *)model;


- (void)updatePropItem:(QX9_GCKnapsackPropModel_MY7 *)prop;

- (void)updateGiftItem:(QX9_GCKnapsackGiftModel_MY7 *)gift;

- (void)updateVipItem:(QX9_GCKnapsackVipModel_MY7 *)vip;

- (void)updateDecorationItem:(QX9_GCKnapsackDecorationModel_MY7 *)decoration;


@property (nonatomic, copy) void (^rightBtnHandler)(id model);

@property (nonatomic ,copy) void(^helpHandler)(id model);

@end

NS_ASSUME_NONNULL_END
