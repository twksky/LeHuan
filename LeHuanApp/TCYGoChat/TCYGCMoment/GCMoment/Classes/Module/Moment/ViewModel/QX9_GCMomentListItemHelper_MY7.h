//
//  GCMomentListItemHelper.h
//  GCMoment
//
//  Created by HuanZheng on 2022/1/20.
//
// 动态类别 model 转 cellItem 逻辑处理

#import <Foundation/Foundation.h>
#import "QX9_GCMomentModel_MY7.h"

typedef NS_ENUM(NSUInteger, GCMomentItemHelperBusinessType) {
    GCMomentItemHelperBusinessTypeNone,
    GCMomentItemHelperBusinessTypeSameCity,//同城
    GCMomentItemHelperBusinessTypeAll,     //全部
    GCMomentItemHelperBusinessTypeAttention,//关注
    GCMomentItemHelperBusinessTypePersonal,//个人动态
    GCMomentItemHelperBusinessTypeDetail,  //动态详情
};

@class GCMomentBaseCellItem;

NS_ASSUME_NONNULL_BEGIN

@protocol GCMomentListItemHelperProtocol <NSObject>
@optional
//评论事件回调
- (void)commentClickEvent:(QX9_GCMomentModel_MY7 *)momentModel item:(GCMomentBaseCellItem *)item;

/// 分享点击
- (void)shareClickEvent:(QX9_GCMomentModel_MY7 *)momentModel item:(GCMomentBaseCellItem *)item;
@end

@interface QX9_GCMomentListItemHelper_MY7 : NSObject
//持有者
@property (nonatomic, weak) UIViewController<GCMomentListItemHelperProtocol> *target;
//业务类型
@property (nonatomic, assign) GCMomentItemHelperBusinessType businessType;

//通过接口返回的列表数据生产对应的cellItem列表
- (NSArray *)itemsTransformFromModels:(NSArray<QX9_GCMomentModel_MY7 *> *)models;

//通过接口model 生产 cellItem
- (GCMomentBaseCellItem *)itemFromModel:(QX9_GCMomentModel_MY7 *)model;

@end

NS_ASSUME_NONNULL_END
