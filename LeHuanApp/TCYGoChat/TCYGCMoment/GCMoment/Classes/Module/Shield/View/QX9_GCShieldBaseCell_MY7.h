//
//  GCShieldBaseCell.h
//  GCMoment
//
//  Created by Yufei on 2022/2/28.
//

#import <UIKit/UIKit.h>
#import "QX9_GCShieldMomentListModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCShieldBaseCell_MY7 : UITableViewCell

/// 图片点击
@property (nonatomic, copy) void(^imgClickBlk)(NSInteger index, NSArray <GCPhotoModel *> * imgArr);

/// 去用户详情
@property (nonatomic, copy) void(^goUserInfoBlk)(int64_t userId);

/// 取消屏蔽
@property (nonatomic, copy) void(^cancelBlockBlk)(GCShieldMomentItem * data);

@property (nonatomic, strong, readonly) GCShieldMomentItem * moment;
@property (nonatomic, strong,readonly) GCUserModel * userInfo;

/// 头像
@property (nonatomic, strong) UIButton * headV;
// 昵称
@property (nonatomic, strong) UIButton * nameLab;


/// 取消屏蔽
@property (nonatomic, strong) UIButton * cancelBlockBtn;


- (void)setCellData:(GCShieldMomentItem *)data;

//布局
- (void)setupView;

/// 当张图片视频显示区域大小
+ (CGSize)photoContentSizeWithItem:(GCPhotoModel *)photo;

@end

NS_ASSUME_NONNULL_END
