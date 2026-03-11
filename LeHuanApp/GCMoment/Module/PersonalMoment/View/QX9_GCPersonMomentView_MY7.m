//
//  QX9_GCPersonMomentView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/3/29.
//

#import "QX9_GCPersonMomentView_MY7.h"
#import "YYCategoriesMacro.h"
#import "GCPublic.h"
#import "QX9_GCMomentPhotosCell_MY7.h"
#import "QX9_GCMomentSignatureCell_MY7.h"
#import "QX9_GCMomentVideoCell_MY7.h"
#import "GCMomentModuleService.h"
#import "QX9_GCMomentListItemHelper_MY7.h"
#import "GCApi+Moment.h"

#import "GCMomentSyncCenter.h"
#import "QX9_GCMomentPublishView_MY7.h"
#import "QX9_GCMomentPublishManager_MY7.h"

@interface QX9_GCPersonMomentView_MY7 ()<UITableViewDelegate,UITableViewDataSource, MWPageStateDelegate>

@property (nonatomic, strong)UITableView *tableView;

//逻辑处理类
@property (nonatomic, strong) QX9_GCMomentListItemHelper_MY7 *itemHelper;
//发布入口
@property (nonatomic, strong) QX9_GCMomentPublishView_MY7 *publishView;
//数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//总数
@property (nonatomic, assign) NSUInteger totalNum;
//@property (nonatomic, strong) TAUserModel *owner;

@end

@implementation QX9_GCPersonMomentView_MY7

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [[GCMomentSyncCenter shareInstance] removeObserver:self];
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        
        [self setupView];
    }
    return self;
}


- (void)setupView
{
    [self addSubview:self.tableView];
    self.tableView.backgroundColor = [UIColor clearColor];
    
    self.tableView.makePageState(MWPageStateEmptyData).font(Fnt(14)).titleColor(GCColor_Text4).title(@"暂无动态").image([UIImage imageNamed:@"moment_icon_list_empty"]).backgroundColor([UIColor whiteColor]);
    
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    //elf.tableView.allowsSelection = NO;
    //self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 130)];
    [self.tableView registerClass:[QX9_GCMomentPhotosCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentSignatureCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentVideoCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class)];
   
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self addSubview:self.publishView];
    [self.publishView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(44, 44));
        make.right.mas_equalTo(-12);
        make.bottom.mas_equalTo(-40);
    }];
    
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
    
    [self bindData];
}

#pragma mark - getter

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:(CGRectZero) style:UITableViewStylePlain];
        _tableView.separatorColor = [UIColor clearColor];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.backgroundColor = [UIColor clearColor];
        //[self addSubview:_tableView];
        _tableView.estimatedRowHeight = 240.0f;
        _tableView.rowHeight = UITableViewAutomaticDimension;
        _tableView.tag = 9999;
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 10)];
        _tableView.bounces = NO;
        if (@available(iOS 11.0, *)) {
            //_tableView.estimatedRowHeight = 0;
           // _tableView.estimatedSectionHeaderHeight = 0;
           // _tableView.estimatedSectionFooterHeight = 0;
           // _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
        
    }
    return _tableView;
}


/*
- (UITableView *)tableView
{
    if(!_tableView){
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.backgroundColor = UIColor.clearColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        //_tableView.estimatedRowHeight = 60;
       // _tableView.rowHeight = UITableViewAutomaticDimension;
      
        _tableView.bounces = NO;
        //CGFloat bottomH = 56 + SafeArea_H;
       // _tableView.contentInset = UIEdgeInsetsMake(0, 0, bottomH, 0);
        
        [self addSubview:_tableView];
    }
    return _tableView;
}
*/

- (QX9_GCMomentListItemHelper_MY7 *)itemHelper {
    if (!_itemHelper) {
        
        _itemHelper = [[QX9_GCMomentListItemHelper_MY7 alloc] init];
        //_itemHelper.target = GoChat.currentVc;
        
        _itemHelper.businessType = GCMomentItemHelperBusinessTypePersonal;
    }
    return _itemHelper;
}

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (QX9_GCMomentPublishView_MY7 *)publishView {
    if (!_publishView) {
        _publishView = [[QX9_GCMomentPublishView_MY7 alloc] initWithFrame:CGRectZero];
       // @weakify(self);
        _publishView.clickHandler = ^{
           // @strongify(self);
            [[QX9_GCMomentPublishManager_MY7 shareInstance] startByPickImagesFromVC:GoChat.currentVc];
        };
    }
    return _publishView;
}




- (void)setOwner:(TAUserModel *)owner
{
    _owner = owner;
    
    if (_owner.userId == MWCache.user.userId) {
        [self addNotification];
    }
    [self getNetData:NO];
    
    self.publishView.hidden = _owner.userId != MWCache.user.userId;
}




/// 请求网络数据
/// @param isLoadNext 是否为加载更多
- (void)getNetData:(BOOL)isLoadNext {
    if (!isLoadNext) {
        self.tableView.nextPosition = 0;
    }
    @weakify(self);
    [[[[self.api makeDataClass:GCMomentListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCMomentListModel *listModel = [GCMomentListModel yy_modelWithJSON:response.responseObject];
        if (!isLoadNext) {
            [self.dataSource removeAllObjects];
            self.tableView.mj_footer = nil;
            [self.tableView setPageStateWithResponseCode:response.code hasData:listModel.items.count userInfo:nil];
        }
        [listModel.items enumerateObjectsUsingBlock:^(QX9_GCMomentModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            obj.owner = self.owner;
        }];
        if (listModel.total) {
            self.totalNum = listModel.total;
            
        }
        NSArray *items = [self.itemHelper itemsTransformFromModels:listModel.items];
        [self.dataSource addObjectsFromArray:items];
        if (listModel.hasNext) {
            [self addTableViewRefreshFooter];
        }
        [self.tableView refreshSuccessWithNextPosition:listModel.nextPos];
        
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView refreshFailure];
        if (!isLoadNext && self.dataSource.count == 0) {
            [self.tableView setPageStateWithResponseCode:response.code hasData:NO userInfo:nil];
        }
    }] getPersonalMomentWithPos:self.tableView.nextPosition size:20 userId:self.owner.userId];
}

/// 加载更多添加
- (void)addTableViewRefreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

#pragma mark -binddata

       /// 数据相关初始化
- (void)bindData {
        
    @weakify(self);
        [[GCMomentSyncCenter shareInstance] registerObserver:self changeHandler:^(GCMomentSyncEvent event, int64_t uid, NSUInteger num, BOOL state) {
            if (event != GCMomentSyncEventBlock &&  event != GCMomentSyncEventDelete) {
                return;
            }
            __block GCMomentBaseCellItem *targetItem = nil;
            [weak_self.dataSource enumerateObjectsUsingBlock:^(GCMomentBaseCellItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if (obj.momentId == uid) {
                    targetItem = obj;
                    *stop = YES;
                }
            }];
            if (targetItem) {
                [weak_self.dataSource removeObject:targetItem];
                weak_self.totalNum -= 1;
                
                [weak_self.tableView reloadData];
                if (weak_self.dataSource.count == 0) {
                    [weak_self.tableView reloadPageState:MWPageStateEmptyData];
                }
            }
        }];
        
}
          
       
       

#pragma mark - notification
- (void)addNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(publishMomentSuccessAction) name:GCNotification_SendMomentSuccess object:nil];
}


/// 动态发布成功
- (void)publishMomentSuccessAction {
    
    [self getNetData:NO];
}
#pragma mark - UITableViewDataSource && UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    GCMomentBaseCellItem *item = [self.dataSource objectAtIndex:indexPath.row];
    item.cellLocation = GCMomentListCellLocation_OtherUser;
    if (!item) {
        return UITableViewCell.new;
    }
    QX9_GCMomentBaseCell_MY7 *cell = nil;
    
    switch (item.type) {
        case GCMomentListCellTypePhoto:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeVideo:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeSignature:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class) forIndexPath:indexPath];
            break;
        default:
            cell = QX9_GCMomentBaseCell_MY7.new;
            break;
    }
   
    if (indexPath.row == self.dataSource.count-1) {
        item.isShowLine = NO;
    }
    [cell reloadWithItem:item];
    
    cell.getTopLikeView.hidden = YES;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

/*
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 240.f;
}
*/

@end
