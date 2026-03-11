//
//  GCChatSettingViewController.h
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//

#import "GCBaseTableViewController.h"
#import "TCYGCChatViewModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSettingViewController_MY7 : GCBaseTableViewController

- (id)init __attribute__((unavailable("init not available, call initWithFamilyId instead")));
- (id)new __attribute__((unavailable("new not available, call initWithFamilyId instead")));


/// 传入家族id
/// @param familyId id
- (instancetype)initWithFamilyId:(int64_t)familyId;

- (instancetype)initWithChatViewModel:(GCChatViewModel *)chatVm;


@end

NS_ASSUME_NONNULL_END
