//
//  GCImageMessageTableViewCell.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  图片消息Cell

#import "QX9_GCBaseMessageTableViewCell_MY7.h"

@interface QX9_GCImageMessageTableViewCell_MY7 : QX9_GCBaseMessageTableViewCell_MY7

/** 图片 */
@property (strong, nonatomic) UIImageView             *imgView;

/** 遮罩，上传图片时显示 */
@property (strong, nonatomic) UIView                  *coverView;

/** 转圈 */
@property (strong, nonatomic) UIActivityIndicatorView *activityView;

/** 上传进度百分比 */
@property (strong, nonatomic) UILabel                 *progressLb;

//
@property (strong, nonatomic) UIImageView             *clickImgView;
@property (strong, nonatomic) UILabel                 *clickLabel;
@property (strong, nonatomic) UILabel                 *exLabel;


@end


