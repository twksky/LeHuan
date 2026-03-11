//
//  GCTipMessageTableViewCell.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  提示消息通用Cell，包括以下类型
//  1、撤回消息类型
//  2、系统消息类型

#import "GCMessageTableViewCell.h"
#import <YYText/YYLabel.h>

@interface QX9_GCTipMessageTableViewCell_MY7 : GCMessageTableViewCell

/** 背景容器 */
@property (nonatomic, strong) UIView             *boxView;

/** 内容文本 */
@property (nonatomic, strong) YYLabel            *textLb;

/** 图片 */
@property (nonatomic, strong) UIImageView        *imgView;

@end



