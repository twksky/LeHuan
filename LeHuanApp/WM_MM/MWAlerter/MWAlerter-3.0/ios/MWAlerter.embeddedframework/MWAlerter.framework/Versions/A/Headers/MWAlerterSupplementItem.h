//
//  MWAlerterSupplementItem.h
//  MWAlerter
//
//  Created by alfie on 2022/7/20.
//
//  弹窗插入自定义视图模型

#import <Foundation/Foundation.h>
#import "MWAlerterDefines.h"

/// 自定义视图插入的位置
typedef NS_ENUM(NSUInteger, MWAlerterSupplementPosition) {
    MWAlerterSupplementPositionNone,    ///< 不定义位置，直接根据content的frame布局
    MWAlerterSupplementPositionHeader, ///< 位于整个弹窗上方的头部，在弹窗外部
    MWAlerterSupplementPositionTop, ///< 位于弹窗内部的顶部中间
    MWAlerterSupplementPositionLeftTop, ///< 位于弹窗内部的左上角
    MWAlerterSupplementPositionRightTop, ///< 位于弹窗内部的右上角
    MWAlerterSupplementPositionTitle, ///< 位于弹窗内部的标题
    MWAlerterSupplementPositionBelowTitle, ///< 位于弹窗标题下方，在msg上方
    MWAlerterSupplementPositionMsg, ///< 位于弹窗内部的msg
    MWAlerterSupplementPositionBelowMsg, ///< 位于弹窗Msg下方，在底部按钮上方
    MWAlerterSupplementPositionCenter, ///< 位于弹窗内部的中心
    MWAlerterSupplementPositionBottom, ///< 位于弹窗内部最下方，居中
    MWAlerterSupplementPositionLeftBottom, ///< 位于弹窗内部左下角
    MWAlerterSupplementPositionRightBottom, ///< 位于弹窗内部右下角
    MWAlerterSupplementPositionFooter, ///< 位于整个弹窗下方的尾部，在弹窗外部
};


@interface MWAlerterSupplementItem : NSObject

/** 内容，支持图片，字符串，富文本，UIView */
@property (nonatomic, strong) UIView        *content;

/** 位置 */
@property (nonatomic, assign) MWAlerterSupplementPosition position;

/** 相对位置坐标的偏移量 */
@property (nonatomic, assign) CGPoint       offset;

/** 外间距 */
@property (nonatomic, assign) UIEdgeInsets  margin;

/** 点击回调 */
@property (nonatomic, copy) MWAlerterHandler action;

/// 构造方法
+ (instancetype)supplementWithContent:(UIView *)content position:(MWAlerterSupplementPosition)position action:(MWAlerterHandler)action;


@end



