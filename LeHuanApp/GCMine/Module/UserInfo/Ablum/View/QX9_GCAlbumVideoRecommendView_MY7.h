//
//  GCAlbumVideoRecommendView.h
//  GCMine
//
//  Created by HuanZheng on 2022/7/8.
//

#import <UIKit/UIKit.h>

/// 点击类型
typedef NS_ENUM(NSUInteger, GCAlbumVideoRecommendViewActionType) {
    GCAlbumVideoRecommendViewActionTypeReSubmit,  //重新提交
    GCAlbumVideoRecommendViewActionTypeCover,     //封面
    GCAlbumVideoRecommendViewActionTypeVideo,     //视频
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAlbumVideoRecommendView_MY7 : UIView

@property (nonatomic, copy) void(^didClickHandler)(GCAlbumVideoRecommendViewActionType actionType);

/// 刷新数据
- (void)reloadWithCover:(NSString *)cover videoFirstFrame:(NSString *)videoFirstFrame underReview:(BOOL)underReview;
@end

NS_ASSUME_NONNULL_END
