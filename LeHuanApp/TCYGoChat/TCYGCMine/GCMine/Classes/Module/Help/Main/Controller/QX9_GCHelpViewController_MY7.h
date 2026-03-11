//
//  GCHelpViewController.h
//  GCMine
//
//  Created by 麦迪逊 on 2022/1/12.
//
//  帮助与反馈 （弃用，使用统一的wkweb控制器）

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHelpViewController_MY7 : GCBaseViewController

/*
 * 地址规则：
 * 具体问题地址：${baseUrl}/help/list/分类id/?id=具体问题id&title=(分类标题)
 */
/* 完整地址 */
@property(nonatomic,strong)NSString *url;
@end

NS_ASSUME_NONNULL_END
