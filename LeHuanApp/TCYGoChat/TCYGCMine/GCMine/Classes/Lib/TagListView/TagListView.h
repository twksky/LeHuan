//
//  TagListView.h
//  
//
//  Created by Yufei on 2022/1/13.
//  Copyright © 2022 ghx. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TagItemModel.h"

@interface TagListView : UIView

/// 多选 default NO
@property (nonatomic, assign) BOOL isMutiSel;
/// 多选最多选择数量 default 10
@property (nonatomic, assign) NSInteger maxSelNum;
/**
 *  设置单一颜色[item背景]
 */
@property(nonatomic)UIColor * signalTagColor;

//lab文字左右边距 default 7
@property (nonatomic, assign) CGFloat horPadding;
//lab文字上下边距 default 3
@property (nonatomic, assign) CGFloat verPadding;
//lab间距离 default 10
@property (nonatomic, assign) CGFloat labHorMargin;
//lab间距离 default 10
@property (nonatomic, assign) CGFloat labVerMargin;
@property (nonatomic, assign) UIEdgeInsets edgeInset;


/// 字体 颜色 【TagItemModel 内容优先级高于 这边的设置，TagItemModel 未设置采用这边的配置】
@property (nonatomic, strong) UIColor * fontColor;
@property (nonatomic, strong) UIColor * fontSelColor;
@property (nonatomic, strong) UIColor * bgColor;
@property (nonatomic, strong) UIColor * bgSelColor;

@property (nonatomic, strong) UIFont * itemFont;

/// 单元格的 圆角
@property (nonatomic, assign)  CGFloat itemCornerRadio;

//折叠的num
@property (nonatomic, assign) int limitNum;

/**
 *  回调统计选中tag
 */
@property(nonatomic,copy)void (^didSelectItemBlock)(NSArray*arr);
/**
 *  多选已选了最多了
 */
@property(nonatomic,copy)void (^didSelectHasMaxBlock)(void);

//YES 只显示选中状态,不可操作
@property(nonatomic) BOOL canTouch;
/**
 *  标签文本赋值 要自定义单个的配置，自定义属性出来
 */
-(void)setTagWithTagArray:(NSArray <TagItemModel *> *)arr;

/// 设置默认选中状态
/// @param selArr 选中的
- (void)setTagSelArr:(NSArray <TagItemModel *> *)selArr;


@end
