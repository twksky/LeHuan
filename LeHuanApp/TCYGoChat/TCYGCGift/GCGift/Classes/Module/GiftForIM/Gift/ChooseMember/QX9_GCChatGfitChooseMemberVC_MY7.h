//
//  GCChatGfitChooseMemberVC.h
//  GCGift
//
//  Created by xqh on 2022/3/1.
//
// 礼物选择多人

#import "GCBaseTableViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatGfitChooseMemberVC_MY7 : GCBaseTableViewController

@property (nonatomic, copy) void(^selectMembersHandle)(NSArray *members);

@property (nonatomic, strong) NSArray *allMembers;

@end

NS_ASSUME_NONNULL_END
