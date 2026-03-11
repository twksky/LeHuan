//
//  GCMapSearchViewController.m
//  AFBrowser
//
//  Created by Apple on 2023/4/26.
//

#import "QX9_GCMapSearchViewController_MY7.h"
#import <AMapLocationKit/AMapLocationKit.h>
#import <MAMapKit/MAMapKit.h>
#import <AMapSearchKit/AMapSearchKit.h>
#import <GCPublic/GCPublic.h>
#import "UIButton+Extension.h"
#import "QX9_GCSeachLoactionCell_MY7.h"
#import "QX9_GCSearchLoactionModel_MY7.h"
#import "NSString+Extension.h"
#import "IQKeyboardManager.h"
#import "MWCache+MemoryAndDisk.h"

static NSInteger const locationTimeout = 2;
static NSInteger const reGeocodeTimeout = 2;
static NSInteger const locationListBgViewDefaultHeight = 336;
static NSInteger const locationListBgViewMaxHeight = 515;
static NSInteger const searchBgViewDefaultTopEdge = 15;
static NSInteger const searchBgViewMaxTopEdge = 49;
static NSInteger const poiSearchRequestOffset = 20;
static NSInteger const poiSearchRequestRadius = 500;
static NSString * const poiSearchRequestType = @"汽车服务|汽车销售|汽车维修|摩托车服务|餐饮服务|购物服务|生活服务|体育休闲服务|医疗保健服务|住宿服务|风景名胜|商务住宅|政府机构及社会团体|科教文化服务|交通设施服务|金融保险服务|公司企业|道路附属设施|地名地址信息|公共设施";
static NSString * const locationCellId = @"GCSeachLoactionCell";



@interface QX9_GCMapSearchViewController_MY7 ()<MAMapViewDelegate, AMapLocationManagerDelegate, AMapSearchDelegate, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIScrollViewDelegate, UIGestureRecognizerDelegate>


@property (nonatomic, strong) MAMapView *mapView;//地图
@property (nonatomic, strong) UIImageView *centerAnnotation;//地图中心Annotation
@property (nonatomic, strong) UIButton *cancelBtn;//取消按钮
@property (nonatomic, strong) UIButton *sendBtn;//发送按钮
@property (nonatomic, strong) UIButton *locationBtn;//定位按钮
@property (nonatomic, strong) UIView *cornerBgView;//圆角背景视图
@property (nonatomic, strong) UIView *locationListBgView;//位置列表背景视图
@property (nonatomic, strong) UIButton *searchBtn;//搜索按钮
@property (nonatomic, strong) UITableView *tableView;//位置列表
@property (nonatomic, strong) UIView *emptyView;//空白占位视图
@property (nonatomic, strong) UILabel *noSearchResultLab;//空白占位视图提示语
@property (nonatomic, strong) UIView *searchBgView;//搜索背景视图
@property (nonatomic, strong) UIImageView *searchIcon;//搜索图标
@property (nonatomic, strong) UITextField *searchTF;//搜索输入框
@property (nonatomic, strong) UIButton *searchCancelBtn;//搜索取消按钮
@property (nonatomic, strong) UIButton *dropBtn;//搜索时下移按钮
@property (nonatomic, strong) AMapLocationManager *locationManager;//定位管理
@property (nonatomic, strong) AMapSearchAPI *searchAPI;//搜索API
@property (nonatomic, strong) CLLocation *currentLocation;//现在定位的位置
@property (nonatomic, strong) CLLocation *centerLocation;//地图中心的位置
@property (nonatomic, assign) NSInteger currentPage;//页码
@property (nonatomic, assign) NSInteger selectedIndex;//选中位置索引
@property (nonatomic, assign) BOOL isSearch;//是否正在搜索
@property (nonatomic, assign) BOOL isAnimating;//是否正在进行动画
@property (nonatomic, assign) BOOL isEditing;//是否正在编辑
@property (nonatomic, strong) NSMutableArray <QX9_GCSearchLoactionModel_MY7 *> *locationList;//位置array
@property (nonatomic, strong) NSString *searchKeyword;//搜索关键字
@property (nonatomic, assign) NSInteger locationListBgViewHeight;//位置列表背景视图高度
@property (nonatomic, assign) NSInteger searchBgViewTopEdge;//搜索背景视图顶部距离父视图的高度
@property (nonatomic, assign) CLAuthorizationStatus currentStatus;//记录现在的位置使用权限
@property (nonatomic, assign) BOOL isCanSendLocation; //是否可以发送位置


@end

@implementation QX9_GCMapSearchViewController_MY7

#pragma mark - life cycle
- (void)viewDidLoad {
    [super viewDidLoad];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hideKeyboard)];
    tap.delegate = self;
    [self.view addGestureRecognizer:tap];
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.selectedIndex = -1;
    [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
    //[IQKeyboardManager sharedManager].shouldResignOnTouchOutside = YES;
    
    [self setupSubviews];
    [self initLocateData];
}

- (void)initLocateData {
    NSNumber *latitude = MWCache.latitude;
    NSNumber *longitude = MWCache.longitude;
    if (latitude && longitude) {
        self.currentLocation = [[CLLocation alloc] initWithLatitude:[latitude doubleValue] longitude:[longitude doubleValue]];
        self.centerLocation = [[CLLocation alloc] initWithLatitude:[latitude doubleValue] longitude:[longitude doubleValue]];
        [self handleLocatedSuccess];
    } else {
        self.currentLocation = nil;
        self.centerLocation = nil;
    }
    if (@available(iOS 14.0, *)) {
        self.currentStatus = [[CLLocationManager alloc] init].authorizationStatus;
    } else {
        self.currentStatus = [CLLocationManager authorizationStatus];
    }
    [self startLocate:YES];
}

- (void)setupSubviews {
    self.locationListBgViewHeight = locationListBgViewDefaultHeight + SafeArea_H;
    self.searchBgViewTopEdge = searchBgViewDefaultTopEdge;
    [self setupMapView];
    [self setupNavView];
    [self setupLocationListView];
}

- (void)setupNavView {
    
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.cancelBtn];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.sendBtn];
}

- (void)setupMapView {
    [self.view addSubview:self.mapView];
    [_mapView addSubview:self.locationBtn];
    [_mapView addSubview:self.centerAnnotation];
    [self layoutMapView];
}

- (void)layoutMapView {
    [_mapView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.equalTo(self.view);
        make.height.equalTo(@(Screen_H - (self.locationListBgViewHeight - 15)));
    }];
    [_locationBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.width.height.equalTo(@53);
        make.right.equalTo(_mapView).offset(- 5);
        make.bottom.equalTo(_mapView).offset(- 45);
    }];
    [_centerAnnotation mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(_mapView);
    }];
}

- (void)setupLocationListView {
    //背景图
    [self.view addSubview:self.cornerBgView];
    [_cornerBgView addSubview:self.dropBtn];
    [_cornerBgView addSubview:self.locationListBgView];
    
    //搜索
    [_locationListBgView addSubview:self.searchBtn];
    [_locationListBgView addSubview:self.searchBgView];
    [_searchBgView addSubview:self.searchIcon];
    [_searchBgView addSubview:self.searchTF];
    [_locationListBgView addSubview:self.searchCancelBtn];
    
    //tableView
    [_locationListBgView addSubview:self.tableView];
    
    //空白占位图
    [_locationListBgView addSubview:self.emptyView];
    [_emptyView addSubview:self.noSearchResultLab];
    
    [self layoutLocationListView];
}

- (void)layoutLocationListView {
    //背景图
    [_cornerBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.view);
        make.height.equalTo(@(self.locationListBgViewHeight));
    }];
    [_dropBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.height.equalTo(@19);
        make.width.equalTo(@39);
        make.top.equalTo(_cornerBgView).offset(15);
        make.centerX.equalTo(_cornerBgView);
    }];
    [_locationListBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.view);
        make.top.equalTo(_cornerBgView).offset(self.searchBgViewTopEdge);
    }];
    
    //搜索
    [_searchBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_locationListBgView).offset(16);
        make.right.equalTo(_locationListBgView).offset(- 16);
        make.top.equalTo(_locationListBgView);
        make.height.equalTo(@32);
    }];
    [_searchBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_locationListBgView);
        make.left.equalTo(_locationListBgView).offset(16);
        make.right.equalTo(_locationListBgView).offset(- 55);
        make.height.equalTo(@32);
    }];
    [_searchIcon mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_searchBgView).offset(10);
        make.width.equalTo(@14);
        make.height.equalTo(@15);
        make.centerY.equalTo(_searchBgView);
    }];
    [_searchTF mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_searchIcon.mas_right).offset(11);
        make.right.equalTo(_searchBgView);
        make.top.bottom.equalTo(_searchBgView);
    }];
    [_searchCancelBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_searchBgView.mas_right).offset(5);
        make.height.equalTo(@32);
        make.width.equalTo(@40);
        make.centerY.equalTo(_searchBgView);
    }];
    
    //tableView
    [_tableView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(_locationListBgView);
        make.top.equalTo(_locationListBgView).offset(48);
    }];
    
    //空白占位图
    [_emptyView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(_locationListBgView);
        make.top.equalTo(_locationListBgView).offset(48);
    }];
    [_noSearchResultLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(_emptyView);
    }];
}

#pragma mark - logic
//开始定位
- (void)startLocate:(BOOL)canUpdateCenterPoint {
    __weak typeof(self) weakSelf = self;
    [self.locationManager requestLocationWithReGeocode:NO completionBlock:^(CLLocation *location, AMapLocationReGeocode *regeocode, NSError *error) {
        if (error) {
            
            if (error.code == AMapLocationErrorLocateFailed) {
                NSNumber *latitude = nil;
                NSNumber *longitude = nil;
                if (latitude && longitude) {
                    self.currentLocation = [[CLLocation alloc] initWithLatitude:[latitude doubleValue] longitude:[longitude doubleValue]];
                    if (canUpdateCenterPoint) {
                        self.centerLocation = [[CLLocation alloc] initWithLatitude:[latitude doubleValue] longitude:[longitude doubleValue]];
                        [self.mapView setCenterCoordinate:self.centerLocation.coordinate animated:YES];
                    }
                    [self handleLocatedSuccess];
                }
                
                return;
            }
        }
        
        if (regeocode) {
            
        }
        if ([weakSelf canUpdateCurrentLocation:location]) {
            weakSelf.currentLocation = location;
            
            MWCache.longitude = @(location.coordinate.longitude);
            MWCache.latitude = @(location.coordinate.latitude);
            
            //[ZYKeyValueStore saveNumber:@(location.coordinate.latitude) withObjectId:kZYIMLocationLatitudeKey userId:nil];
           // [ZYKeyValueStore saveNumber:@(location.coordinate.longitude) withObjectId:kZYIMLocationLongitudeKey userId:nil];
            if (canUpdateCenterPoint) {
                weakSelf.centerLocation = location;
                [weakSelf.mapView setCenterCoordinate:location.coordinate animated:YES];
            }
            [weakSelf handleLocatedSuccess];
           
        }
    }];
}

//定位成功
- (void)handleLocatedSuccess {
   // self.selectedIndex = -1;
    self.isCanSendLocation = YES;
    self.currentPage = 1;
    if (!self.isSearch) {
        [self searchNearbyLocationList];
    }
    [self refreshSendButtonState];
}

//是否需要更新定位信息
- (BOOL)canUpdateCurrentLocation:(CLLocation *)location {
    if (self.currentLocation != nil) {
        if (self.currentLocation.coordinate.latitude == location.coordinate.latitude && self.currentLocation.coordinate.longitude == location.coordinate.longitude) {
            return NO;
        }
    }
    return YES;
}

//刷新发送按钮状态
- (void)refreshSendButtonState {
    if (self.isCanSendLocation && self.selectedIndex >= 0) {
        _sendBtn.enabled = YES;
        _sendBtn.backgroundColor = GCColor_Main;
        
    } else {
        _sendBtn.enabled = NO;
        _sendBtn.backgroundColor = GCColorFromStringA(@"F53A67", 0.3);
    }
}



//刷新搜索结果页面
- (void)refreshSearchResultState {
    if (self.locationList && self.locationList.count) {
        self.tableView.hidden = NO;
        self.emptyView.hidden = YES;
    } else {
        if (self.isSearch && (self.searchKeyword.length < 1 || self.searchKeyword == nil)) {
            self.tableView.hidden = YES;
            self.emptyView.hidden = YES;
        } else {
            self.tableView.hidden = YES;
            self.emptyView.hidden = NO;
        }
    }
}

//刷新搜索状态
- (void)refreshLocationListBgViewState {
    if (self.isSearch) {
        self.searchBtn.hidden = YES;
        self.searchBgView.hidden = NO;
        self.searchCancelBtn.hidden = NO;
    } else {
        self.searchBgView.hidden = YES;
        self.searchCancelBtn.hidden = YES;
        self.searchBtn.hidden = NO;
    }
}

//改变搜索页面的大小
- (void)changeSearchBgViewAndMapViewSize:(BOOL)isDefaultSize {
    if (self.isAnimating) {
        return;
    }
    __weak typeof(self) weakSelf = self;
    if (isDefaultSize) {
        [UIView animateWithDuration:2 animations:^{
            weakSelf.isAnimating = YES;
            weakSelf.locationListBgViewHeight = locationListBgViewDefaultHeight + SafeArea_H;
            weakSelf.searchBgViewTopEdge = searchBgViewDefaultTopEdge;
            [weakSelf layoutMapView];
            [weakSelf layoutLocationListView];
        } completion:^(BOOL finished) {
            if (finished) {
                weakSelf.isAnimating = NO;
            }
        }];
    } else {
        [UIView animateWithDuration:2 animations:^{
            weakSelf.isAnimating = YES;
            weakSelf.locationListBgViewHeight = locationListBgViewMaxHeight + SafeArea_H;
            weakSelf.searchBgViewTopEdge = searchBgViewMaxTopEdge;
            [weakSelf layoutMapView];
            [weakSelf layoutLocationListView];
        } completion:^(BOOL finished) {
            if (finished) {
                weakSelf.isAnimating = NO;
            }
        }];
    }
}

//搜索位置：目标位置周边500米
- (void)searchNearbyLocationList {
    AMapPOIAroundSearchRequest *request = [[AMapPOIAroundSearchRequest alloc] init];
    request.location = [AMapGeoPoint locationWithLatitude:self.centerLocation.coordinate.latitude longitude:self.centerLocation.coordinate.longitude];
    request.sortrule = 0;
    request.requireExtension = YES;
    request.radius = poiSearchRequestRadius;
    request.types = poiSearchRequestType;
    request.offset = poiSearchRequestOffset;
    request.page = self.currentPage;
    request.special = YES;
    [self.searchAPI AMapPOIAroundSearch:request];
}

//搜索位置：关键字匹配
- (void)searchLocationListWithKeyword:(NSString *)keyword {
    AMapPOIKeywordsSearchRequest *request = [[AMapPOIKeywordsSearchRequest alloc] init];
    request.location = [AMapGeoPoint locationWithLatitude:self.currentLocation.coordinate.latitude longitude:self.currentLocation.coordinate.longitude];
    request.keywords = keyword;
    request.sortrule = 0;
    request.requireExtension = NO;
    request.types = poiSearchRequestType;
    request.page = self.currentPage;
    request.offset = poiSearchRequestOffset;
    request.cityLimit = NO;
    [self.searchAPI AMapPOIKeywordsSearch:request];
}

//加载数据
- (void)loadLocation {
    if (self.isSearch) {
        [self searchLocationListWithKeyword:self.searchKeyword];
    } else {
        if (self.currentLocation == nil) {
            [self startLocate:YES];
        } else {
            [self searchNearbyLocationList];
        }
    }
}


#pragma mark - click event
//取消离开页面
- (void)cancelAction:(UIButton *)button {
    [self.navigationController popViewControllerAnimated:YES];
}

//发送位置
- (void)sendAction:(UIButton *)button {
    //防止数组越界引起的奔溃
    if (self.selectedIndex >= self.locationList.count || self.selectedIndex < 0) {
        return;
    }
    [self.navigationController popViewControllerAnimated:YES];
    
    QX9_GCSearchLoactionModel_MY7 *location = (QX9_GCSearchLoactionModel_MY7 *)self.locationList[self.selectedIndex];
    if (self.selectLocationBlock) {
        self.selectLocationBlock(location);
    }
}

//定位
- (void)locateAction:(UIButton *)button {
    [self refreshSendButtonState];
    [self startLocate:YES];
}

//点击搜索
- (void)beginSearchAction:(UIButton *)button {
    [self.searchAPI cancelAllRequests];
    self.isSearch = YES;
    [self refreshLocationListBgViewState];
   // self.selectedIndex = - 1;
    self.isCanSendLocation = NO;
    [self refreshSendButtonState];
    [self.locationList removeAllObjects];
    [self.tableView reloadData];
    [self refreshSearchResultState];
    [self.searchTF becomeFirstResponder];
    [self changeSearchBgViewAndMapViewSize:NO];
}

//取消搜索
- (void)cancelSearchAction:(UIButton *)button {
    [self.view endEditing:YES];
    self.isSearch = NO;
    [self refreshLocationListBgViewState];
    [self changeSearchBgViewAndMapViewSize:YES];
    self.searchKeyword = nil;
    self.searchTF.text = nil;
    self.currentPage = 1;
   // self.selectedIndex = - 1;
    self.isCanSendLocation = YES;
    [self loadLocation];
}

//下移搜索
- (void)dropDownBgView:(UIButton *)button {
    [self.view endEditing:YES];
    if (self.searchKeyword == nil || self.searchKeyword.length < 1) {
        self.isSearch = NO;
        [self refreshLocationListBgViewState];
        self.currentPage = 1;
        //self.selectedIndex = - 1;
       // self.isCanSendLocation = NO;
       // [self refreshSendButtonState];
        [self searchNearbyLocationList];
    }
    [self changeSearchBgViewAndMapViewSize:YES];
}

#pragma mark - edit event
- (void)searchTextChange:(UITextField *)textField {
    self.searchKeyword = [textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    self.currentPage = 1;
   // self.selectedIndex = - 1;
    self.isCanSendLocation = NO;
    [self refreshSendButtonState];
    if (self.searchKeyword.length) {
        [self loadLocation];
    } else {
        [self.locationList removeAllObjects];
        [self.tableView reloadData];
        [self refreshSearchResultState];
    }
}

#pragma mark - tap event
- (void)hideKeyboard {
    [self.view endEditing:YES];
}

#pragma mark - UITextFieldDelegate
- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    self.isEditing = YES;
    if (self.searchKeyword == nil || self.searchKeyword.length < 1) {
        self.isSearch = YES;
        [self refreshLocationListBgViewState];
        self.selectedIndex = - 1;
        self.isCanSendLocation = NO;
        [self refreshSendButtonState];
        [self.locationList removeAllObjects];
        [self.tableView reloadData];
        [self refreshSearchResultState];
    }
    [self changeSearchBgViewAndMapViewSize:NO];
    return YES;
}

- (BOOL)textFieldShouldEndEditing:(UITextField *)textField {
    self.isEditing = NO;
    self.isCanSendLocation = YES;
    [self refreshSendButtonState];
    return YES;
}

#pragma mark - MAMapViewDelegate
- (void)mapViewDidFinishLoadingMap:(MAMapView *)mapView {
    
}

- (void)mapViewDidFailLoadingMap:(MAMapView *)mapView withError:(NSError *)error {
    
}

- (void)mapView:(MAMapView *)mapView mapDidMoveByUser:(BOOL)wasUserAction {
    if (!self.isSearch && wasUserAction) {
        self.centerLocation = [[CLLocation alloc] initWithLatitude:mapView.centerCoordinate.latitude longitude:mapView.centerCoordinate.longitude];
        self.currentPage = 1;
        //self.selectedIndex = - 1;
        self.isCanSendLocation = NO;
        [self refreshSendButtonState];
        self.selectedIndex = 0;
        if (self.currentLocation == nil) {
            [self startLocate:NO];
        } else {
            [self searchNearbyLocationList];
        }
    }
}

- (MAAnnotationView *)mapView:(MAMapView *)mapView viewForAnnotation:(id<MAAnnotation>)annotation {
    if ([annotation isKindOfClass:MAUserLocation.class]) {
        static NSString *poiIdentifier = @"PointIdentifier";
        MAAnnotationView *annotationView = (MAAnnotationView*)[mapView dequeueReusableAnnotationViewWithIdentifier:poiIdentifier];
        if (annotationView == nil) {
            annotationView = [[MAPinAnnotationView alloc] initWithAnnotation:annotation reuseIdentifier:poiIdentifier];
        }
        annotationView.canShowCallout = NO;
        annotationView.image = [GCMineModuleService imageNamed:@"icon_msg_location_point"];
        return annotationView;
    }
    return nil;
}

#pragma mark - AMapLocationManagerDelegate
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 140000
//- (void)amapLocationManager:(AMapLocationManager *)manager doRequireTemporaryFullAccuracyAuth:(CLLocationManager *)locationManager completion:(void (^)(NSError *))completion {
//    if (@available(iOS 14.0, *)) {
//        [locationManager requestTemporaryFullAccuracyAuthorizationWithPurposeKey:@"PurposeKey" completion:^(NSError *error){
//            if (completion) {
//                completion(error);
//            }
//        }];
//    }
//}

- (void)amapLocationManager:(AMapLocationManager *)manager locationManagerDidChangeAuthorization:(CLLocationManager*)locationManager {
    
    BOOL isAuth = YES;
    
    if (isAuth) {
        if (@available(iOS 14.0, *)) {
            if (self.currentStatus == locationManager.authorizationStatus) {
                return;
            }
            self.currentStatus = locationManager.authorizationStatus;
        }
        [self initLocateData];
    }
}
#endif

- (void)amapLocationManager:(AMapLocationManager *)manager doRequireLocationAuth:(CLLocationManager *)locationManager {
    [locationManager requestAlwaysAuthorization];
}

- (void)amapLocationManager:(AMapLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    
    BOOL isAuth = YES;
    
    if (isAuth) {
        if (self.currentStatus == status) {
            return;
        }
        self.currentStatus = status;
        [self initLocateData];
    }
}

- (void)amapLocationManager:(AMapLocationManager *)manager didFailWithError:(NSError *)error {
    
//    if (error.code == AMapLocationErrorNoFullAccuracyAuth) {//适配iOS14
//        [UIDevice showLocationAuthWithoutPermissionsAlert:^(NSUInteger buttonIndex) {
//            if (buttonIndex == 0) {
//                [self.navigationController popViewControllerAnimated:YES];
//            }
//        }];
//    }
}

#pragma mark - AMapSearchDelegate
- (void)onPOISearchDone:(AMapPOISearchBaseRequest *)request response:(AMapPOISearchResponse *)response {
    if (self.tableView.mj_footer) {
        [self.tableView.mj_footer resetNoMoreData];
    }
    if (response.pois.count == 0) {
        if (self.tableView.mj_footer) {
            self.tableView.mj_footer = nil;
        }
        if (request.page == 1) {
            [self.locationList removeAllObjects];
            [self.tableView reloadData];
            [self refreshSearchResultState];
        }
        return;
    }
    
    if (response.pois.count < poiSearchRequestOffset && request.page > 1) {
        if (self.tableView.mj_footer) {
            self.tableView.mj_footer = nil;
        }
    }
    
    NSMutableArray *tempArray = [NSMutableArray array];
    for (AMapPOI *poi in response.pois) {
        QX9_GCSearchLoactionModel_MY7 *model = [[QX9_GCSearchLoactionModel_MY7 alloc] initWithAMapPOI:poi andCurrentLocation:self.currentLocation];
        [tempArray addObject:model];
    }
    if (request.page == 1) {
        self.locationList = [NSMutableArray arrayWithArray:tempArray];
        if (!self.isSearch) {
            self.selectedIndex = 0;
            self.isCanSendLocation = YES;
            [self refreshSendButtonState];
        }
    } else {
        [self.locationList addObjectsFromArray:tempArray];
    }
    if (self.selectedIndex >= 0 && self.selectedIndex < self.locationList.count) {
        QX9_GCSearchLoactionModel_MY7 *model = (QX9_GCSearchLoactionModel_MY7 *)self.locationList[self.selectedIndex];
        model.isSelected = YES;
    }
    [self refreshSearchResultState];
    [self.tableView reloadData];
    
    if (!self.tableView.mj_footer && request.page == 1 && response.pois.count == poiSearchRequestOffset) {
       WeakSelf(self)
        [self.tableView attachRefreshFooterBlock:^{
           StrongSelf(self)
            [self loadLocation];
        }];
        
    }
    self.currentPage = request.page + 1;
    
}

- (void)AMapSearchRequest:(id)request didFailWithError:(NSError *)error {
    if (self.currentPage == 1) {
       // self.selectedIndex = - 1;
        self.isCanSendLocation = NO;
        [self refreshSendButtonState];
        [self.tableView reloadData];
    }
}

#pragma mark - UITableViewDelegate & UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.locationList.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 73;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCSeachLoactionCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:locationCellId];
    QX9_GCSearchLoactionModel_MY7 *model = (QX9_GCSearchLoactionModel_MY7 *)self.locationList[indexPath.row];
    [cell updateCellData:model keyword:self.searchKeyword];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == self.selectedIndex) {
        return;
    }
    //防止数组越界引起奔溃
//    if (self.selectedIndex >= 0 && self.selectedIndex < self.locationList.count) {
//        ZYIMLocationModel *oldModel = (ZYIMLocationModel *)self.locationList[self.selectedIndex];
//        oldModel.isSelected = NO;
//    }
    
    for (QX9_GCSearchLoactionModel_MY7 *model in self.locationList) {
        model.isSelected = NO;
    }
    
    self.selectedIndex = indexPath.row;
    QX9_GCSearchLoactionModel_MY7 *newModel = (QX9_GCSearchLoactionModel_MY7 *)self.locationList[self.selectedIndex];
    newModel.isSelected = YES;
    CLLocationCoordinate2D coordinate = CLLocationCoordinate2DMake(newModel.latitude, newModel.longitude);
    [self.mapView setCenterCoordinate:coordinate animated:YES];
    [self refreshSendButtonState];
    [self.tableView reloadData];
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    //解决偶现bug：无法正确的调整控件的frame
    if (self.isEditing) {
        return;
    }
    if (scrollView == self.tableView) {
        CGFloat offsetY = self.tableView.contentOffset.y;
        if (offsetY < 0) {
            [self.tableView setContentOffset:CGPointMake(0, 0) animated:NO];
        }
        [self changeSearchBgViewAndMapViewSize:offsetY > 0 ? NO : YES];
    }
}

#pragma mark - UIGestureRecognizerDelegate
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    // 若为UITableViewCellContentView（即点击了tableViewCell），则不截获Touch事件
    if ([NSStringFromClass([touch.view class]) isEqualToString:@"UITableViewCellContentView"]) {
        return NO;
    }
    return  YES;
}

#pragma mark - getter
- (MAMapView *)mapView {
    if (!_mapView) {
        _mapView = [[MAMapView alloc] init];
        _mapView.showsScale = NO;
        _mapView.showsCompass = NO;
        _mapView.showsUserLocation = YES;
        _mapView.userTrackingMode = MAUserTrackingModeFollowWithHeading;
        _mapView.zoomLevel = 15;
        _mapView.delegate = self;
    }
    return _mapView;
}

- (UIImageView *)centerAnnotation {
    if (!_centerAnnotation) {
        _centerAnnotation = [[UIImageView alloc] initWithImage:[GCMineModuleService imageNamed:@"icon_search_location_anno"]];
        _centerAnnotation.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _centerAnnotation;
}



- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
        [_cancelBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
        [_cancelBtn setTitleColor:GCColor_Main forState:UIControlStateHighlighted];
        _cancelBtn.titleLabel.font = GCFont_Regular(14);
        [_cancelBtn addTarget:self action:@selector(cancelAction:) forControlEvents:UIControlEventTouchUpInside];
        
        _cancelBtn.frame = CGRectMake(0, 0, 50, 30);
        
    }
    return _cancelBtn;
}

- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_sendBtn setTitle:@"确定" forState:UIControlStateNormal];
        [_sendBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_sendBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateHighlighted];
        [_sendBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateDisabled];
        
        _sendBtn.frame = CGRectMake(0, 0, 50, 30);
        _sendBtn.titleLabel.font = GCFont_Regular(14);
        [_sendBtn addTarget:self action:@selector(sendAction:) forControlEvents:UIControlEventTouchUpInside];
        _sendBtn.layer.masksToBounds = YES;
        _sendBtn.layer.cornerRadius = 3;
        _sendBtn.enabled = NO;
        _sendBtn.backgroundColor = GCColor_Main;
    }
    return _sendBtn;
}

- (UIButton *)locationBtn {
    if (!_locationBtn) {
        _locationBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_locationBtn setImage:[GCMineModuleService imageNamed:@"icon_search_locate"] forState:UIControlStateNormal];
        [_locationBtn setImage:[GCMineModuleService imageNamed:@"icon_search_locate"] forState:UIControlStateHighlighted];
        [_locationBtn addTarget:self action:@selector(locateAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _locationBtn;
}

- (UIView *)locationListBgView {
    if (!_locationListBgView) {
        _locationListBgView = [[UIView alloc] init];
        _locationListBgView.backgroundColor = [UIColor whiteColor];
    }
    return _locationListBgView;
}

- (UIView *)cornerBgView {
    if (!_cornerBgView) {
        _cornerBgView = [[UIView alloc] init];
        _cornerBgView.layer.masksToBounds = YES;
        _cornerBgView.layer.cornerRadius = 15;
        _cornerBgView.backgroundColor = [UIColor whiteColor];
    }
    return _cornerBgView;
}

- (UIButton *)searchBtn {
    if (!_searchBtn) {
        _searchBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_searchBtn setTitle:@"搜索地点" forState:UIControlStateNormal];
        [_searchBtn setTitleColor:[UIColor colorWithHexString:@"#999999"] forState:UIControlStateNormal];
        [_searchBtn setTitleColor:[UIColor colorWithHexString:@"#999999"] forState:UIControlStateHighlighted];
        [_searchBtn setImage:[GCMineModuleService imageNamed:@"icon_location_search"] forState:UIControlStateNormal];
        [_searchBtn setImage:[GCMineModuleService imageNamed:@"icon_location_search"] forState:UIControlStateHighlighted];
        _searchBtn.titleLabel.font = GCFont_Regular(14);
        _searchBtn.backgroundColor = [UIColor colorWithHexString:@"#EDEDED"];
        _searchBtn.layer.masksToBounds = YES;
        _searchBtn.layer.cornerRadius = 3;
        [_searchBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:6];
        [_searchBtn addTarget:self action:@selector(beginSearchAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _searchBtn;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
        [_tableView registerClass:QX9_GCSeachLoactionCell_MY7.class forCellReuseIdentifier:locationCellId];
        if (@available(iOS 11.0, *)) {
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        }
        _tableView.hidden = YES;
    }
    return _tableView;
}

- (UIView *)emptyView {
    if (!_emptyView) {
        _emptyView = [[UIView alloc] init];
        _emptyView.backgroundColor = [UIColor whiteColor];
        _emptyView.hidden = YES;
    }
    return _emptyView;
}

- (UILabel *)noSearchResultLab {
    if (!_noSearchResultLab) {
        _noSearchResultLab = [[UILabel alloc] init];
        _noSearchResultLab.text = @"无搜索结果";
        _noSearchResultLab.textColor = UIColor.whiteColor;
        _noSearchResultLab.font = GCFont_Regular(18);
    }
    return _noSearchResultLab;
}

- (UIView *)searchBgView {
    if (!_searchBgView) {
        _searchBgView = [[UIView alloc] init];
        _searchBgView.backgroundColor = [UIColor colorWithHexString:@"#EDEDED"];
        _searchBgView.layer.masksToBounds = YES;
        _searchBgView.layer.cornerRadius = 3;
        _searchBgView.hidden = YES;
    }
    return _searchBgView;
}

- (UIButton *)dropBtn {
    if (!_dropBtn) {
        _dropBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_dropBtn setImage:[GCMineModuleService imageNamed:@"icon_msg_location_drop"] forState:UIControlStateNormal];
        [_dropBtn setImage:[GCMineModuleService imageNamed:@"icon_msg_location_drop"] forState:UIControlStateHighlighted];
        [_dropBtn addTarget:self action:@selector(dropDownBgView:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _dropBtn;
}

- (UIImageView *)searchIcon {
    if (!_searchIcon) {
        _searchIcon = [[UIImageView alloc] initWithImage:[GCMineModuleService imageNamed:@"icon_location_search"]];
        _searchIcon.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _searchIcon;
}

- (UITextField *)searchTF {
    if (!_searchTF) {
        _searchTF = [[UITextField alloc] init];
        _searchTF.borderStyle = UITextBorderStyleNone;
        _searchTF.placeholder = @"搜索地点";
        _searchTF.clearButtonMode = UITextFieldViewModeAlways;
        _searchTF.font = GCFont_Regular(14);
        [_searchTF addTarget:self action:@selector(searchTextChange:) forControlEvents:UIControlEventEditingChanged];
        _searchTF.delegate = self;
    }
    return _searchTF;
}

- (UIButton *)searchCancelBtn {
    if (!_searchCancelBtn) {
        _searchCancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_searchCancelBtn setTitle:@"取消" forState:UIControlStateNormal];
        [_searchCancelBtn setTitleColor:[UIColor colorWithHexString:@"#666666"] forState:UIControlStateNormal];
        [_searchCancelBtn setTitleColor:[UIColor colorWithHexString:@"#666666"] forState:UIControlStateHighlighted];
        _searchCancelBtn.titleLabel.font = GCFont_Regular(14);
        _searchCancelBtn.hidden = YES;
        [_searchCancelBtn addTarget:self action:@selector(cancelSearchAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _searchCancelBtn;
}

- (AMapLocationManager *)locationManager {
    if (!_locationManager) {
        _locationManager = [[AMapLocationManager alloc] init];
        _locationManager.delegate = self;
        _locationManager.pausesLocationUpdatesAutomatically = NO;
        _locationManager.desiredAccuracy = kCLLocationAccuracyKilometer;
        _locationManager.locationTimeout = locationTimeout;
        _locationManager.reGeocodeTimeout = reGeocodeTimeout;
        _locationManager.detectRiskOfFakeLocation = NO;
    }
    return _locationManager;
}

- (AMapSearchAPI *)searchAPI {
    if (!_searchAPI) {
        _searchAPI = [[AMapSearchAPI alloc] init];
        _searchAPI.delegate = self;
    }
    return _searchAPI;
}

- (NSMutableArray<QX9_GCSearchLoactionModel_MY7 *> *)locationList {
    if (!_locationList) {
        _locationList = [NSMutableArray array];
    }
    return _locationList;
}

@end
