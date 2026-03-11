//
//  QX9_GCLoginInputBaseViewController_MY7.h
//  GCLogin
//
//  Created by pst on 2022/1/13.
//
//  登录文本输入父类控制器
#import "GCBaseViewController.h"
#import "QX9_GCLoginInputView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLoginInputBaseViewController_MY7 : GCBaseViewController

/** 主标题 */
@property (nonatomic, strong) UILabel *mainLab;
/** 副标题 */
@property (nonatomic, strong) UILabel *subLab;
@end

NS_ASSUME_NONNULL_END
