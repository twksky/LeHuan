//
//  GCHomeListItemGreetView.h
//  AFBrowser
//
//  Created by pst on 2022/2/15.
//
//  首页打招呼/私信view
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeListItemGreetView_MY7 : UIView

/** model */
@property (nonatomic, strong) GCHomeListItemModel *model;

@property (nonatomic, copy) void(^actionsHandler)(NSInteger index);

+ (CGFloat)viewWidth;

+ (CGFloat)btnHeight;

+ (CGFloat)viewHeight;

@end

NS_ASSUME_NONNULL_END
