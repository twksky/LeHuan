//
//  GCChatSettingCellInterface.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/17.
//
// 聊天设置cell刷新协议

#import <Foundation/Foundation.h>
#import "QX9_GCChatSettingCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@protocol QX9_GCChatSettingCellInterface_MY7 <NSObject>
//cell刷新方法
- (void)reloadCellWithItem:(QX9_GCChatSettingCellItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
