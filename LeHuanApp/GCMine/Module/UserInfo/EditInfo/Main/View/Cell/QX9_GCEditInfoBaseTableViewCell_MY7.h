//
//  GCEditInfoBaseTableViewCell.h
//  GCMine
//
//  Created by pst on 2022/1/28.
//
//  编辑资料基类cell
#import <UIKit/UIKit.h>

#import "GCPublic.h"


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditInfoBaseTableViewCell_MY7 : UITableViewCell
/**
 *  UI
 */
/** 主标题 */
@property (nonatomic, strong) UILabel *mainLab;
/** 副标题 */
@property (nonatomic, strong) UILabel *subLab;
/** 箭头 */
@property (nonatomic, strong) UIImageView *arrowImg;
/** 分割线 */
@property (nonatomic, strong) UIView *lineView;
/** 奖励 */
//@property (nonatomic, strong) YYLabel *awardLab;

@property (nonatomic, strong) UILabel *awardLab;

@property (nonatomic, strong) UIView *cornerView;

@property (nonatomic, strong) UILabel *placeLb;

/** 数据 */
@property (nonatomic, strong) QX9_GCEditInfoItemModel_MY7 *itemModel;

@property (nonatomic, strong) UIImageView *lineImgV;

@end

NS_ASSUME_NONNULL_END
