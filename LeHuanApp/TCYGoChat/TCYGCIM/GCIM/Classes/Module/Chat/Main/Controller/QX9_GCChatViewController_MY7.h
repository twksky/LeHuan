//
//  GCChatViewController.h
//  GCIM
//
//  Created by alfie on 2022/1/12.
//
//  聊天控制器

#import "GCBaseTableViewController.h"
#import <GCPublic/GCChatViewModel.h>

@interface QX9_GCChatViewController_MY7 : GCBaseTableViewController

/** ViewModel */
@property (nonatomic, strong) GCChatViewModel     *chatVm;


#if DEBUG
@property (strong, nonatomic) NSTimer            *testTimer;

@property (nonatomic, assign) int testCount;
#endif

@property (nonatomic, assign) BOOL shiti;

@end



