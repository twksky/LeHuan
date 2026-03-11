//
//  GCUserInfoPhotoCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/17.
//
// 用户详情 照片cell  我的照片，最新动态   

#import <UIKit/UIKit.h>
#import "QX9_GCUserInfoBaseCell_MY7.h"
#import "UICollectionView+SideRefresh.h"
NS_ASSUME_NONNULL_BEGIN

typedef enum : NSUInteger {
    GCUserInfoPhotoCellTypeMineDynamic, //我的动态 【有添加按钮】
    GCUserInfoPhotoCellTypeMineAlbum, //我的相册 【有添加按钮】
    GCUserInfoPhotoCellTypeOtherDynamic, //他人的动态 【无添加按钮】
} GCUserInfoPhotoCellType;

@interface QX9_GCUserInfoPhotoCell_MY7 : QX9_GCUserInfoBaseCell_MY7

@property (nonatomic, strong, readonly) UICollectionView * collectionV;
/// 图片item点击回调
@property (nonatomic, copy) void(^photoItemClickBlk)(GCUserInfoPhotoCellType type, int index);

/// 加载更多
@property (nonatomic, copy) void(^footerBlk)(void);

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier withType:(GCUserInfoPhotoCellType)type;
/// 设置数据
/// @param imgItemArrs 数据
- (void)setCellData:(NSArray *)imgItemArrs imgKey:(NSString *)imgKey total:(int64_t)total title:(NSString *)title;


- (void)hiddenFooterView;

- (UIView *)getBrowerIndexView:(NSInteger)index;

@end

NS_ASSUME_NONNULL_END
