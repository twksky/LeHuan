//
//  GCFamilyRecAlert.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/26.
//
// 家族推荐view


#import <Foundation/Foundation.h>
#import "QX9_GCFamilyRecListModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRecAlert_MY7 : NSObject

///  推荐家族弹窗
/// @param title 标题
/// @param des 描述
/// @param itemArr 推荐项
/// @param applyAllAction 一键申请回调
/// @param closeAction 关闭按钮点击回调
+ (void)alertRecommendFamilysWithTitle:(NSString *)title
                                   des:(NSString *)des
                               itemArr:(NSArray <GCFamilyRecItem *> *)itemArr
                        applyAllAction:(void(^)(NSArray <GCFamilyRecItem *> * itemArr, void(^applyCallBackBlk)(void)))applyAllAction
                           closeAction:(void(^)(NSInteger index))closeAction;

@end

NS_ASSUME_NONNULL_END
