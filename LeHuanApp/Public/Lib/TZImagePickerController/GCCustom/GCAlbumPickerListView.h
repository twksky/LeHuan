//
//  GCAlbumPickerListView.h
//  GCPublic
//
//  Created by HuanZheng on 2022/3/25.
//

#import <UIKit/UIKit.h>

@class TZAlbumModel;
NS_ASSUME_NONNULL_BEGIN

@protocol GCAlbumPickerListViewDelegate <NSObject>

/// 选择相册回调
- (void)didSelectAlbum:(TZAlbumModel *)model;
/// 点击背景隐藏回调
- (void)didDismissByTapBgView;
@end

@interface GCAlbumPickerListView : UIView
//代理
@property (nonatomic, weak) id<GCAlbumPickerListViewDelegate> delegate;
//显示
- (void)show;
//隐藏
- (void)hide;

@end

NS_ASSUME_NONNULL_END
