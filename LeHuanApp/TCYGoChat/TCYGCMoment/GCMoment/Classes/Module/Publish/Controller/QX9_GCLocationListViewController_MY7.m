//
//  GCLocationListViewController.m
//  GCMoment
//
//  Created by HuanZheng on 2022/2/14.
//

#import "QX9_GCLocationListViewController_MY7.h"
#import <AMapFoundationKit/AMapFoundationKit.h>
#import <AMapSearchKit/AMapSearchKit.h>
#import <AMapLocationKit/AMapLocationKit.h>
#import <GCPublic/GCPublic.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCLocationModel.h>
#import "QX9_GCLocationListCell_MY7.h"
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/QX9_GCLocationManager_MY7.h>

@interface QX9_GCLocationListViewController_MY7 ()<AMapSearchDelegate>
//搜索类
@property (nonatomic, strong) AMapSearchAPI *search;
//定位类
@property (nonatomic, strong) AMapLocationManager *locationManager;
//位置表
@property (nonatomic, strong) NSMutableArray *dataSource;
@end

@implementation QX9_GCLocationListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// View初始化和布局
- (void)setupViews {
    [self initNavigationItemWithTitle:@"选择地址" backgroundColor:UIColor.whiteColor showLine:NO];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 20)];
    [self.tableView registerClass:QX9_GCLocationListCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCLocationListCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H);
        make.left.right.bottom.mas_equalTo(0);
    }];
}

/// 数据初始化和绑定
- (void)bindData {
    self.locationManager = [[AMapLocationManager alloc] init];
    self.search = [[AMapSearchAPI alloc] init];
    self.search.delegate = self;
    CGFloat latitude = MWCache.latitude.floatValue;
    CGFloat longitude = MWCache.longitude.floatValue;
    if (!latitude || !longitude) {
        MWToast.showHud();
        [[QX9_GCLocationManager_MY7 shareInstance] startSingleLocationWithIsUpdateServer:YES completionBlock:^(CLLocation *location, AMapLocationReGeocode *regeocode, NSError *error) {
            [MWToast clear];
            [self startPOIAroundSearchWithLatitude:location.coordinate.latitude longitude:location.coordinate.longitude];
        }];
    } else {
        [self startPOIAroundSearchWithLatitude:latitude longitude:longitude];
    }
    
}

- (void)startPOIAroundSearchWithLatitude:(CGFloat)latitude longitude:(CGFloat)longitude {
    AMapPOIAroundSearchRequest *request = [[AMapPOIAroundSearchRequest alloc] init];
    request.location            = [AMapGeoPoint locationWithLatitude:latitude longitude:longitude];
    request.sortrule            = 0;
    request.requireExtension    = YES;
    [self.search AMapPOIAroundSearch:request];
}


#pragma mark - AMapSearchDelegate

/**
 * @brief 当请求发生错误时，会调用代理的此方法.
 * @param request 发生错误的请求.
 * @param error   返回的错误.
 */
- (void)AMapSearchRequest:(id)request didFailWithError:(NSError *)error {
    [self.tableView reloadPageState:MWPageStateFailed];
}

/**
 * @brief POI查询回调函数
 * @param request  发起的请求，具体字段参考 AMapPOISearchBaseRequest 及其子类。
 * @param response 响应结果，具体字段参考 AMapPOISearchResponse 。
 */
- (void)onPOISearchDone:(AMapPOISearchBaseRequest *)request response:(AMapPOISearchResponse *)response {
    self.dataSource = [response.pois mutableCopy];
    [self.tableView reloadData];
}

#pragma mark - UITableViewDataSource && UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    AMapPOI *model = [self.dataSource objectAtIndex:indexPath.row];
    QX9_GCLocationListCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCLocationListCell_MY7.class) forIndexPath:indexPath];
    NSString *address = [NSString stringWithFormat:@"%@%@%@", model.city, model.district, model.address];
    [cell reloadCellWithTitle:model.name subTitle:address showLine:YES];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 79.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    AMapPOI *item = [self.dataSource objectAtIndex:indexPath.row];
    GCLocationModel *model = [GCLocationModel new];
    model.city = item.city;
    model.latitude = @(item.location.latitude).stringValue;
    model.longitude = @(item.location.longitude).stringValue;
    model.detail = item.name;
    [self.dataSource addObject:model];
    !self.didSelectLocationHandler ?: self.didSelectLocationHandler(model);
    [self.navigationController popViewControllerAnimated:YES];
}

@end
