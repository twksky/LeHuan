//
//  QX9_GCSubPersonMomentViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/26.
//

#import "QX9_GCSubPersonMomentViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <AFPageClient/AFPageTableView.h>
#import "GCPublic.h"
#import "GCUserDetailModel.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCSubPersonMomentViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,AFPageClientChildViewControllerDelegate>

@property (nonatomic, strong)  UITableView * tableView;
@property (nonatomic, copy) void(^scrollCallback)(UIScrollView *scrollView);

@property (nonatomic, strong) UIView *momentView;

@property (nonatomic, strong)GCUserDetailModel *userDetail;

@property (nonatomic, strong)UITableView *aTabelView;
@property (nonatomic, assign)BOOL hasFirstLoad;
@end

@implementation QX9_GCSubPersonMomentViewController_MY7

- (instancetype)init
{
    self = [super init];
    if (self) {
    
        
        
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor whiteColor];
    [self setupView];
   
}



- (void)setupView
{
    self.aTabelView = (UITableView *)[self.momentView viewWithTag:9999];
    [self.view addSubview:self.momentView];
   // self.momentView.backgroundColor = [UIColor clearColor];
   
    
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.momentView.frame =  self.view.bounds;
    self.aTabelView.frame = self.view.bounds;
    
}


- (void)setTableViewContent
{
    if (MWCache.user.userId != self.userDetail.user.userId) {
        CGFloat bottomH = 56 + SafeArea_H;
        self.aTabelView.contentInset = UIEdgeInsetsMake(0, 0, bottomH, 0);
    }
}

#pragma mark - getter

- (UIView *)momentView
{
    if (!_momentView) {
        _momentView = [GCMomentModuleService personMomentView];
    }
    return _momentView;
}




- (void)startLoadDataWithUser:(GCUserDetailModel *)userDetail
{
    _userDetail = userDetail;
    
    
    
}



- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    !self.scrollCallback ?: self.scrollCallback(scrollView);
}

#pragma mark - JXPagingViewListViewDelegate

- (UIView *)listView {
    return self.view;
}

- (UIScrollView *)listScrollView {
    
    return self.aTabelView;
}

- (void)listViewDidScrollCallback:(void (^)(UIScrollView *))callback {
    self.scrollCallback = callback;
}

- (void)listWillAppear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
   // self.momentView.frame =  self.view.bounds;
   // self.aTabelView.frame = self.view.bounds;
}

- (void)listDidAppear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
    
    if (self.hasFirstLoad) {
        return;
    }
    
    
    if (self.userDetail) {
        self.hasFirstLoad = YES;
        [self.momentView setValue:self.userDetail.user forKey:@"owner"];
        [self setTableViewContent];
    }
   
}

- (void)listWillDisappear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
}

- (void)listDidDisappear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
}

@end
