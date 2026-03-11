//
//  GCShieldVideoCell.h
//  GCMoment
//
//  Created by Yufei on 2022/1/29.
//
// 屏蔽视频动态

#import <UIKit/UIKit.h>
#import "QX9_GCShieldBaseCell_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCShieldVideoCell_MY7 : QX9_GCShieldBaseCell_MY7

/// 视频点击播放
@property (nonatomic, copy) void(^videoPlayBlk)(GCVideoModel * video);

@end

NS_ASSUME_NONNULL_END
