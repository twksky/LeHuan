//
//  GCIntimacyHeaderView.h
//  GCIM
//
//  Created by 无涯 on 2022/8/3.
//
//  亲密度头部视图

#import <UIKit/UIKit.h>
@class QX9_GCIntimacyModel_MY7;

@interface QX9_GCIntimacyHeaderView_MY7 : UIView
///说明按钮
@property (nonatomic, strong) UIButton     *helpBtn;

// 加载数据
- (void)attachData:(QX9_GCIntimacyModel_MY7 *)data;
@end



