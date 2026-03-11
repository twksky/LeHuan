//
//  GCChatSettingCellItem.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/17.
//
// 聊天设置cellItem

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSettingCellItem_MY7 : NSObject
///标题
@property (nonatomic, copy) NSString *cTitle;
///标题颜色
@property (nonatomic, strong) UIColor *titleColor;
/// 空不展示
@property (nonatomic, copy) NSString *desc;
/// 
@property (nonatomic, assign) NSInteger itemId;

///点击事件
@property (nonatomic, copy) void(^didSelectHandler)(id item);

@end

@interface GCChatSettingSwitchCellItem : QX9_GCChatSettingCellItem_MY7

///显示打勾开关类型
@property (nonatomic, assign) BOOL isCircleBtn;
//开关状态
@property (nonatomic, assign) BOOL state;
//状态改变回调
@property (nonatomic, copy) void(^switchChangeHandler)(BOOL state);
@end

@interface GCChatSettingSelectCellItem : QX9_GCChatSettingCellItem_MY7
//选中状态
@property (nonatomic, assign) BOOL state;
//状态改变回调
@property (nonatomic, copy) void(^switchChangeHandler)(BOOL state);
@end


@interface GCChatSettingUserInfoCellItem : QX9_GCChatSettingCellItem_MY7
//头像地址
@property (nonatomic, copy) NSString *iconUrl;
@end

NS_ASSUME_NONNULL_END
