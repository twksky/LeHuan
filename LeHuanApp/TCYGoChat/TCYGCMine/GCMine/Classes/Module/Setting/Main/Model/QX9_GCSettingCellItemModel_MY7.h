//
//  GCSettingItemModel.h
//  GCMine
//
//  Created by Yufei on 2022/1/21.
//
// 设置model

#import <Foundation/Foundation.h>

@class QX9_GCSettingCell_MY7;
@class QX9_GCChargeSettingCell_MY7;
@class QX9_GCAutoHeightSettingCell_MY7;
@class QX9_GCTitleSettingCell_MY7;

NS_ASSUME_NONNULL_BEGIN

/// 设置Cell显示模型
@interface QX9_GCSettingCellItemModel_MY7 : NSObject

/// 描述
@property (nonatomic, copy) NSString * title;
@property (nonatomic, strong) NSMutableAttributedString * attr;

/// 内容
@property (nonatomic, copy) NSString * content;

/// 描述
@property (nonatomic, copy) NSString * des;

/// 标签名
@property (nonatomic, copy) NSString *tagStr;


/// 标题显示红点
@property (nonatomic, assign) BOOL titleShowRedPoint;

//点击事件
@property (nonatomic, copy) void(^didSelectHandler)(QX9_GCSettingCellItemModel_MY7 * item);

@property (nonatomic, weak) QX9_GCSettingCell_MY7 * cell;

@property (nonatomic, weak)QX9_GCChargeSettingCell_MY7 *chargeCell;

@property (nonatomic, weak)QX9_GCAutoHeightSettingCell_MY7 *autoHeightCell;
@property (nonatomic, strong) QX9_GCTitleSettingCell_MY7 *titleCell;

/// 是否隐藏
@property (nonatomic, assign) BOOL isHidden;

@property (nonatomic, copy) NSString *imageName;

@end


/// 设置开关的cell 模型
@interface QX9_GCSettingCellSwitchItemModel_MY7 : QX9_GCSettingCellItemModel_MY7

/// 开关状态
@property (nonatomic, assign) BOOL isOn;



/// 描述在底部
@property (nonatomic, assign) BOOL desIsInBottom;
//开关事件
//@property (nonatomic, copy) void(^switchChangeHandler)(BOOL isOn, UISwitch * switchV);

@property (nonatomic, copy) void(^switchChangeHandler)(BOOL isOn, UIView * switchV);

@end

NS_ASSUME_NONNULL_END
