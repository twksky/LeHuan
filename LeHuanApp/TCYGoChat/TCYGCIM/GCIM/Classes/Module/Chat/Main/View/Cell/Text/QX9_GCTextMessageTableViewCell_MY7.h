//
//  GCTextMessageTableViewCell.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  文本消息Cell

#import "QX9_GCBaseMessageTableViewCell_MY7.h"

@interface QX9_GCTextMessageTableViewCell_MY7 : QX9_GCBaseMessageTableViewCell_MY7

/** 文本内容 */
@property (nonatomic, strong) UILabel            *textLb;


///置顶消息标识
@property (nonatomic, strong) UIImageView *topSign;

@end


