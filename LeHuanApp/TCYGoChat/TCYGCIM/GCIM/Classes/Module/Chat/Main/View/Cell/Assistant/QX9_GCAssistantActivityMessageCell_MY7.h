//
//  GCAssistantActivityCell.h
//  GCIM
//
//  Created by xqh on 2022/6/8.
//
// 小助手 活动公告 cell

#import "QX9_GCBaseMessageTableViewCell_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAssistantActivityMessageCell_MY7 : QX9_GCBaseMessageTableViewCell_MY7

///图片
@property (nonatomic, strong) UIImageView *picImgV;
///标题
@property (nonatomic, strong) UILabel *titleLab;
///副标题
@property (nonatomic, strong) UILabel *desLab;

@end

NS_ASSUME_NONNULL_END
