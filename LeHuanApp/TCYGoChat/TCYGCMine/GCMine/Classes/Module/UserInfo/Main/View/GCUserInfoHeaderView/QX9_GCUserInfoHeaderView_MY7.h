//
//  GCUserInfoHeaderView.h
//  GCMine
//
//  Created by Yufei on 2022/1/15.
//
// 用户详情 头部view

#import <UIKit/UIKit.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCSignView_MY7.h>
#import <GCPublic/GCUserDetailModel.h>
#import <SDCycleScrollView/SDCycleScrollView.h>
#import "QX9_GCAlbumPhotoModel_MY7.h"

@class GCUserDetailModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoHeaderView_MY7 : UIView


/// 去心动界面
@property (nonatomic, copy) void(^shotHeartBlk)(void);

/// 图片浏览
@property (nonatomic, copy) void(^imgScanBlk)(NSInteger index, NSArray <QX9_GCAlbumPhotoModel_MY7 *> *photoArr);

/// 标签等级点击
@property (nonatomic, copy) void(^signBlk)(GCUserDetailModel * info, GCSignViewType type);


/// 录制语音签名
@property (nonatomic, copy) void(^recordVoiceBlk)(void);

/// 关注点击
@property (nonatomic, copy) void(^followBlk)(UIButton * followBtn);

/// 轮播图片
@property (nonatomic, strong) SDCycleScrollView * scrImgV;

/// 设置数据展示
/// @param userDetail 数据
- (void)setData:(GCUserDetailModel *)userDetail;

/// 照片墙数据
/// @param photoArr 图片数组
- (void)setPhotoArr:(NSArray <QX9_GCAlbumPhotoModel_MY7 *> *)photoArr;

/// 重新播放视频
- (void)startPlayVideoIfNeed;


/// 获取轮播图imageView
- (UIView *)SDCycleScrollViewItemImageView:(NSInteger)index;

- (void)showEditWeChatView;


@end

NS_ASSUME_NONNULL_END
