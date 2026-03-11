//
//  QX9_GCVideoScollViewController_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/7/5.
//

#import "QX9_GCVideoScollViewController_MY7.h"
#import "QX9_GCVideoShowManager_MY7.h"
#import <AFNetworking/AFNetworking.h>
#import "QX9_GCVideoListModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCApi+IM.h"

#import <GCPublic/QX9_GCCommonUserGuidanceView_MY7.h>
#import "AFPlayerView.h"

@interface QX9_GCVideoScollViewController_MY7 ()

@property (nonatomic, strong) QX9_GCVideoShowManager_MY7 *manager;

@property (nonatomic, assign) NSInteger page;
@property (nonatomic ,assign) int64_t lastUuid;

@end

@implementation QX9_GCVideoScollViewController_MY7

- (void)dealloc
{
    GCLog(@"-------------GCVideoScollViewController delloc ");
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self.view addSubview:self.manager.portraitScrollView];
    self.view.backgroundColor = UIColor.blackColor;
    self.manager.portraitScrollView.frame = self.view.bounds;
    
    [self setupRefresh];
    [self requestData:YES];
    
    [QX9_GCCommonUserGuidanceView_MY7 showSwitchVideoGuidance];
    [self addNotificationAbserver];
    
}


- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleLightContent;
    [self.navigationController setNavigationBarHidden:YES animated:YES];
   // self.navigationController.view.frame = UIScreen.mainScreen.bounds;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

    [self.navigationController setNavigationBarHidden:NO animated:YES];

}


- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
    [self.manager startCurrentPlay];
}

- (void)viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
    
    [self.manager stopCurrentCellPlay];
}


#pragma mark - notification
- (void)addNotificationAbserver
{
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(endRtc) name:GCNotification_RtcCallEnd object:nil];
}


- (void)endRtc
{

   // [AFPlayerView resumeAllPlayer];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.manager startCurrentPlay];
    });
   
}

#pragma mark -getter

- (QX9_GCVideoShowManager_MY7 *)manager
{
    if(!_manager){
        _manager = [[QX9_GCVideoShowManager_MY7 alloc] init];
    }
    return _manager;
}



- (void)setupRefresh {

    self.lastUuid = 0;
    __weak __typeof(self) weakSelf = self;
    self.manager.portraitScrollView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        __strong __typeof(weakSelf) self = weakSelf;
        [self requestData:YES];
    }];
    
    self.manager.portraitScrollView.mj_footer = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
        __strong __typeof(weakSelf) self = weakSelf;
        self.page++;
        [self requestData:NO];
    }];
}

- (void)endRefresh
{
    [self.manager.portraitScrollView.mj_header endRefreshing];
    [self.manager.portraitScrollView.mj_footer endRefreshing];
}


- (void)requestData:(BOOL)refresh
{
    
    if(refresh){
        self.page = 1;
    }
    WeakSelf(self);
    [[[self.api makeDataClass:QX9_GCVideoShowResponseModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            [self endRefresh];
            if(!response.isSuccess){
                return;
            }
            QX9_GCVideoShowResponseModel_MY7 *showModel = (QX9_GCVideoShowResponseModel_MY7 *)response.data;
            self.lastUuid = showModel.uuid;
            if(self.page == 1){
                [self.manager.dataSource removeAllObjects];
                if(self->_firstVideo) [self.manager.dataSource addObject:self.firstVideo];
            }
            if(showModel.users.count){
                [self.manager.dataSource addObjectsFromArray:showModel.users];
            }
            
            if(showModel.users.count >=10){
               // self.page += 1;
            }else{
                [self.manager.portraitScrollView.mj_footer endRefreshingWithNoMoreData];
            }
            [self.manager reloadData];
            
    }]getVideoList:self.lastUuid page:(int32_t)self.page userId:self.firstVideo.userId] ;
}


@end
