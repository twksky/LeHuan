//
//  GCIMForwardAlertViewModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/23.
//
// GCIMForwardAlertView 的model
#import <Foundation/Foundation.h>
#import <GCPublic/GCPhotoModel.h>
#import "QX9_GCIMForwardMsgModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIMForwardAlertViewModel_MY7 : NSObject
//头像
@property (nonatomic, copy) NSString *avatarUrl;
//昵称
@property (nonatomic, copy) NSString *nickName;
//内容
@property (nonatomic, strong) QX9_GCIMForwardMsgModel_MY7 *contentModel;
//点击回调
@property (nonatomic, copy) void(^clickActionHandler)(NSUInteger index);

/// 图片显示大小
- (CGSize)photoSizeForShow;
/// 计算弹窗大小
- (CGSize)contentSize;
/// 弹窗图片路径
- (NSString *)imageUrl;

@end

NS_ASSUME_NONNULL_END
