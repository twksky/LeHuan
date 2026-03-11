//
//  GCAppealViewController.h
//  GCReport
//
//  Created by xqh on 2022/3/7.
//
// 账号、家族申诉流程


#import "GCBaseViewController.h"
#import "GCUserAppealModel.h"


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAppealViewController_MY7 : GCBaseViewController
//GCUserAppealModel  GCFamilyAppealModel
@property (nonatomic, strong) id appealModel;
///用户或者群 account
@property (nonatomic, copy) NSString * targetAccount;

@property (nonatomic, strong) id alertView;

@end

NS_ASSUME_NONNULL_END
