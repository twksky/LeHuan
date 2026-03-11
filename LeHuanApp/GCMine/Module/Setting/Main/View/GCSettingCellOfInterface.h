//
//  GCSettingCellOfInterface.h
//  Pods
//
//  Created by Yufei on 2022/1/21.
//
//我的设置 cell 协议
#import <Foundation/Foundation.h>
#import "QX9_GCSettingCellItemModel_MY7.h"

@protocol GCSettingCellOfInterface <NSObject>

/// 加载显示数据
/// @param item 数据
- (void)loadCellDate:(QX9_GCSettingCellItemModel_MY7 *)item;

@end

