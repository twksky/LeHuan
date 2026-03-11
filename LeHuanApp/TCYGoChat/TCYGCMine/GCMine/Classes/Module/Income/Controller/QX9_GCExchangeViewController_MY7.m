//
//  GCExchangeViewController.m
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//

#import "QX9_GCExchangeViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCWallet.h>
#import "QX9_GCIncomeItemCell_MY7.h"
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCWithdrawListModel_MY7.h"
#import "UIButton+Extension.h"

@interface QX9_GCExchangeViewController_MY7 ()<UICollectionViewDataSource, UICollectionViewDelegate,UICollectionViewDelegateFlowLayout,UIScrollViewDelegate>

@property (nonatomic, strong) UICollectionViewFlowLayout * layout;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) UICollectionView *shareCV;

/// 底部描述
//@property (nonatomic, strong) YYLabel * footerLabV;

/// 积分余额
@property (nonatomic, strong) UILabel * pointLab;
@property (nonatomic, strong) UILabel * shareLab;

/// 商品列表数据
@property (nonatomic, strong) NSMutableArray <QX9_GCWithdrawItemModel_MY7 *> * dataArr;
@property (nonatomic, strong) NSMutableArray <QX9_GCWithdrawItemModel_MY7 *> * sharedataArr;

@property (nonatomic, strong) UIImageView * headerBgV1;
@property (nonatomic, strong) UIImageView * headerBgV2;
@property (nonatomic, strong) UIButton * introduceBtn1;
@property (nonatomic, strong) UIButton * introduceBtn2;


@end

@implementation QX9_GCExchangeViewController_MY7


#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    
    [self createUI];
//    [self setupData];
//    [self setupData2];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
//    [self setupData];
//    [self setupData2];
    [self makedata];
}

-(void)makedata{
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            int i = 0;
            for (NSDictionary *dic in response.data[@"wallets"]) {
                GCWallethefu *m = [GCWallethefu yy_modelWithJSON:dic];
                if (m.server == self.model.server) {
                    self.model = m;
//                    if (self.model.tixiantype == 0) {
//                        self.amountLabel.text = [NSString stringWithFormat:@"%@", self.model.point];
                        self.pointLab.text =  [NSString stringWithFormat:@"%@",self.model.point];
                        self.shareLab.text =  [NSString stringWithFormat:@"%@",self.model.share];
//                    }else{
////                        self.amountLabel.text = [NSString stringWithFormat:@"%@", self.model.share];
//                        self.pointLab.text =  [NSString stringWithFormat:@"%@",self.model.point];
//                        self.shareLab.text =  [NSString stringWithFormat:@"%@",self.model.share];
//                    }
//                    [self.collectionView reloadData];
//                    [self.shareCV reloadData];
                    
                    [self setupData];
                    [self setupData2];
                    
                    break;
                }
            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }]getWalletBalanceHefu];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- Data
//获取数据
- (void)setupData {
    WeakSelf(self);
    
    [[[self.api makeDataClass:[QX9_GCWithdrawListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        //    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCWithdrawListModel_MY7 * model = response.data;
            
//            self.dataArr = [NSMutableArray arrayWithArray:model.items];
            [self.dataArr removeAllObjects];
            for (QX9_GCWithdrawItemModel_MY7 *ccc in model.items) {
                ccc.model = self.model;
                ccc.tixiantype = 0;
                [self.dataArr addObject:ccc];
//                [self.dataArr addObject:ccc];
//                [self.dataArr addObject:ccc];
//                [self.dataArr addObject:ccc];
//                [self.dataArr addObject:ccc];
            }
            
            [self.collectionView reloadData];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getWithdrawList:1];
}
- (void)setupData2 {
    WeakSelf(self);
    
    [[[self.api makeDataClass:[QX9_GCWithdrawListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        //    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCWithdrawListModel_MY7 * model = response.data;
            
//            self.sharedataArr = [NSMutableArray arrayWithArray:model.items];
            [self.sharedataArr removeAllObjects];
            for (QX9_GCWithdrawItemModel_MY7 *ccc in model.items) {
                ccc.model = self.model;
                ccc.tixiantype = 1;
                [self.sharedataArr addObject:ccc];
//                [self.sharedataArr addObject:ccc];
//                [self.sharedataArr addObject:ccc];
//                [self.sharedataArr addObject:ccc];
//                [self.sharedataArr addObject:ccc];
            }
            
            [self.shareCV reloadData];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getWithdrawList:2];
}


-(void)setModel:(GCWallethefu *)model{
    _model = model;
}

#pragma mark- initUI
- (void)createUI {
    
    self.title = @"提现";
    
    [self creathead];
    
    // 1. 初始化 ScrollView
    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
    self.scrollView.delegate = self;
    self.scrollView.bounces = NO;
    self.scrollView.pagingEnabled = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.alwaysBounceVertical = NO;
    [self.view addSubview:self.scrollView];

    // 2. ScrollView 约束
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.top.offset(NaviBar_H+88+16);
        make.bottom.offset(-SafeArea_H);
    }];

    // 3. 创建一个容器视图来承载两个 CollectionView
    UIView *contentView = [[UIView alloc] init];
    [self.scrollView addSubview:contentView];

    // 4. 设置容器视图约束
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.scrollView);
        make.height.equalTo(self.scrollView);
        // 关键：设置容器宽度为 ScrollView 的两倍
        make.width.equalTo(self.scrollView).multipliedBy(2);
    }];

    // 5. 添加 CollectionView 到容器视图
    [contentView addSubview:self.shareCV];
    [contentView addSubview:self.collectionView];
    
    // 7. ShareCV 约束
    [self.shareCV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.collectionView.mas_right);
        make.top.bottom.right.offset(0);
        make.width.equalTo(contentView).multipliedBy(0.5);
    }];

    // 6. CollectionView 约束
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.offset(0);
        make.width.equalTo(contentView).multipliedBy(0.5);
    }];

    

    // 8. 设置 CollectionView 属性
    _collectionView.backgroundColor = GCColor_Background;
    _shareCV.backgroundColor = GCColor_Background;

    // 9. iOS 11 适配
    if (@available(iOS 11.0, *)) {
        self.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
//        self.collectionView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
//        self.shareCV.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    NSLog(@"ScrollView frame: %@", NSStringFromCGRect(self.scrollView.frame));
    NSLog(@"CollectionView frame: %@", NSStringFromCGRect(self.collectionView.frame));
    NSLog(@"ShareCV frame: %@", NSStringFromCGRect(self.shareCV.frame));
    NSLog(@"CollectionView contentSize: %@", NSStringFromCGSize(self.collectionView.contentSize));
    NSLog(@"ShareCV contentSize: %@", NSStringFromCGSize(self.shareCV.contentSize));
    NSLog(@"CollectionView data count: %lu", (unsigned long)self.dataArr.count);
    NSLog(@"ShareCV data count: %lu", (unsigned long)self.sharedataArr.count);
}

-(void)creathead{
    UIImageView * headerBgV = self.headerBgV1;
    if (!headerBgV) {
        headerBgV = [UIImageView new];
        headerBgV.backgroundColor = [UIColor clearColor];
        headerBgV.contentMode = UIViewContentModeScaleAspectFill;
        headerBgV.clipsToBounds = YES;
        headerBgV.image = [GCMineModuleService imageNamed:@"incomeHeaderBg"];
        headerBgV.layer.cornerRadius = 8;
        headerBgV.userInteractionEnabled = YES;
        [self.view addSubview:headerBgV];
        
        [headerBgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(NaviBar_H);
            make.left.offset(16);
            make.right.offset(-120-10-16);
            make.height.mas_equalTo(88);
        }];
        
        UILabel * desLab = [UILabel new];
        desLab.textColor = [UIColor colorWithWhite:1 alpha:0.7];
        desLab.font = GCFont_Regular(13);
        desLab.text = @"普通收益提现";
        [headerBgV addSubview:desLab];
        [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.offset(16);
        }];
        //积分数量
        UILabel * pointLab = [UILabel new];
        pointLab.textColor = [UIColor whiteColor];
        pointLab.font = GCFont_GilroyBold(30);
        pointLab.tag = 110086;
        [headerBgV addSubview:pointLab];
        [pointLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.top.equalTo(desLab.mas_bottom).offset(10);
        }];
        
        UIButton * introduceBtn = [UIButton new];
        [introduceBtn setTitleColor:[UIColor colorWithWhite:1 alpha:0.7] forState:UIControlStateNormal];
        [introduceBtn setImage:[GCMineModuleService imageNamed:@"incomeRightArrow"] forState:UIControlStateNormal];
        introduceBtn.titleLabel.font = GCFont_Regular(10);
        introduceBtn.titleLabel.lineBreakMode = NSLineBreakByClipping;
        [introduceBtn setTitle:@"提现说明   " forState:UIControlStateNormal];
        [headerBgV addSubview:introduceBtn];
        [introduceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(16);
            make.right.offset(-16);
        }];
//        [introduceBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:7];
        [introduceBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:0];
        [introduceBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            [self introduceAction];
        }];
        self.introduceBtn1 = introduceBtn;
        CGFloat height = [headerBgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
        CGFloat width = Screen_W;
        CGRect frame = headerBgV.frame;
        frame.size.height = height;
        frame.size.width = width;
        headerBgV.frame = frame;
        
        self.pointLab = pointLab;
        self.headerBgV1 = headerBgV;
        UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(headerBgV1Tap:)];
        [self.headerBgV1 addGestureRecognizer:tap1];
    }
    {
        UIImageView * headerBgV = self.headerBgV2;
        if (!headerBgV) {
            headerBgV = [UIImageView new];
            headerBgV.backgroundColor = [UIColor clearColor];
            headerBgV.contentMode = UIViewContentModeScaleAspectFill;
            headerBgV.layer.cornerRadius = 8;
            headerBgV.clipsToBounds = YES;
            headerBgV.image = [GCMineModuleService imageNamed:@"incomeHeaderBg"];
            headerBgV.userInteractionEnabled = YES;
            [self.view addSubview:headerBgV];
            
            [headerBgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.offset(NaviBar_H);
                make.width.offset(120);
                make.right.offset(-16);
                make.height.mas_equalTo(88);
            }];
            
            UILabel * desLab = [UILabel new];
            desLab.textColor = [UIColor colorWithWhite:1 alpha:0.7];
            desLab.font = GCFont_Regular(13);
            desLab.text = @"推广收益提现";
            [headerBgV addSubview:desLab];
            [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.top.offset(16);
            }];
            //积分数量
            UILabel * shareLab = [UILabel new];
            shareLab.textColor = [UIColor whiteColor];
            shareLab.font = GCFont_GilroyBold(30);
            shareLab.tag = 210086;
            [headerBgV addSubview:shareLab];
            [shareLab mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(16);
                make.top.equalTo(desLab.mas_bottom).offset(10);
            }];
            
            
            UIButton * introduceBtn = [UIButton new];
            [introduceBtn setTitleColor:[UIColor colorWithWhite:1 alpha:0.7] forState:UIControlStateNormal];
            [introduceBtn setImage:[GCMineModuleService imageNamed:@"incomeRightArrow"] forState:UIControlStateNormal];
            introduceBtn.titleLabel.font = GCFont_Regular(10);
            introduceBtn.titleLabel.lineBreakMode = NSLineBreakByClipping;
            [introduceBtn setTitle:@"提现说明   " forState:UIControlStateNormal];
            [headerBgV addSubview:introduceBtn];
            [introduceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.offset(16);
                make.right.offset(-16);
            }];
//            [introduceBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:7];
            [introduceBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:0];
            [introduceBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
                [self introduceAction];
            }];
            self.introduceBtn2 = introduceBtn;
            [introduceBtn setHidden:YES];
            
            CGFloat height = [headerBgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
            CGFloat width = Screen_W;
            CGRect frame = headerBgV.frame;
            frame.size.height = height;
            frame.size.width = width;
            headerBgV.frame = frame;
            
            self.shareLab = shareLab;
            self.headerBgV2 = headerBgV;
            self.headerBgV2.alpha = 0.5;
            
            UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(headerBgV2Tap:)];
            [self.headerBgV2 addGestureRecognizer:tap1];
        }
    }
    self.pointLab.text =  [NSString stringWithFormat:@"%@",self.model.point];
    self.shareLab.text =  [NSString stringWithFormat:@"%@",self.model.share];
}


#pragma mark - UICollectionViewDataSource
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    if (collectionView == self.collectionView) {
        return self.dataArr.count;
    }else{
        return self.sharedataArr.count;
    }
}
- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    QX9_GCIncomeItemCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCIncomeItemCell" forIndexPath:indexPath];
    
    if (collectionView == self.collectionView) {
        [cell setCellData:self.dataArr[indexPath.row]];
    }else{
        [cell setCellData:self.sharedataArr[indexPath.row]];
    }
    
    return cell;
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    if (scrollView == self.scrollView) {
        if (scrollView.contentOffset.x <= 0) {
            [self headerBgV1Tap:nil];
        }
        if (scrollView.contentOffset.x >= Screen_W) {
            [self headerBgV2Tap:nil];
        }
    }
}

- (void)headerBgV1Tap:(UITapGestureRecognizer *)tap {
    
    [self.headerBgV1 mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.offset(16);
        make.right.offset(-120-10-16);
        make.height.mas_equalTo(88);
    }];
    [self.headerBgV2 mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.width.offset(120);
        make.right.offset(-16);
        make.height.mas_equalTo(88);
    }];
    
    [self.headerBgV1.superview setNeedsUpdateConstraints];
    [self.headerBgV2.superview setNeedsUpdateConstraints];
    
    [UIView animateWithDuration:0.3 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        
        [self.headerBgV1.superview layoutIfNeeded];
        [self.headerBgV2.superview layoutIfNeeded];
        
        self.headerBgV2.alpha = 0.5;
        self.headerBgV1.alpha = 1;
        
        [self.introduceBtn1 setHidden:NO];
        [self.introduceBtn2 setHidden:YES];
    } completion:^(BOOL finished) {
        
    }];

    [self.scrollView setContentOffset:CGPointMake(0, 0) animated:YES];
}

- (void)headerBgV2Tap:(UITapGestureRecognizer *)tap {
    
    [self.headerBgV1 mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.offset(16);
//        make.right.offset(-120-10-16);
        make.height.mas_equalTo(88);
        make.width.offset(120);
    }];
    [self.headerBgV2 mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
//        make.width.offset(120);
        make.left.offset(120+10+16);
        make.right.offset(-16);
        make.height.mas_equalTo(88);
    }];
    
    
    [self.headerBgV1.superview setNeedsUpdateConstraints];
    [self.headerBgV2.superview setNeedsUpdateConstraints];
    
    [UIView animateWithDuration:0.3 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        [self.headerBgV1.superview layoutIfNeeded];
        [self.headerBgV2.superview layoutIfNeeded];
        
        [self.introduceBtn1 setHidden:YES];
        [self.introduceBtn2 setHidden:NO];
        
        self.headerBgV1.alpha = 0.5;
        self.headerBgV2.alpha = 1;
    } completion:^(BOOL finished) {
        
    }];

    [self.scrollView setContentOffset:CGPointMake(Screen_W, 0) animated:YES];
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    
}

#pragma mark- Event

/// 提现说明
- (void)introduceAction {
    UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeExchangePolicy]];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark- Setting Getting
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        
        
        CGRect frame = CGRectMake(0, 0, Screen_W, Screen_H);
        //    frame.size.width -= 2*spaceItem;
        
        _collectionView = [[UICollectionView alloc] initWithFrame:frame collectionViewLayout:self.layout];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        
        [_collectionView registerClass:[QX9_GCIncomeItemCell_MY7 class] forCellWithReuseIdentifier:@"GCIncomeItemCell"];

//        [_collectionView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"reusableView"];
//        [_collectionView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"reusableViewFooter"];
        
    }
    return _collectionView;
}

- (UICollectionView *)shareCV {
    if (!_shareCV) {
        
        
        CGRect frame = CGRectMake(Screen_W, 0, Screen_W, Screen_H);
        //    frame.size.width -= 2*spaceItem;
        
        _shareCV = [[UICollectionView alloc] initWithFrame:frame collectionViewLayout:self.layout];
        _shareCV.delegate = self;
        _shareCV.dataSource = self;
        
        [_shareCV registerClass:[QX9_GCIncomeItemCell_MY7 class] forCellWithReuseIdentifier:@"GCIncomeItemCell"];

//        [_shareCV registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"reusableView"];
//        [_shareCV registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"reusableViewFooter"];
        
    }
    return _shareCV;
}

- (UICollectionViewFlowLayout *)layout {
    if (!_layout) {
        _layout = [[UICollectionViewFlowLayout alloc] init];
        [_layout setScrollDirection:UICollectionViewScrollDirectionVertical];
        
        
        CGFloat spaceEdge = 16;
        CGFloat spaceItem = 11;
        NSInteger numOfRow = 2;
        
        
        CGFloat itemWidth = floor((Screen_W - 2*spaceEdge - (numOfRow - 1)*spaceItem)/numOfRow);
        CGFloat itemHeight = itemWidth + 30;
        _layout.itemSize = CGSizeMake(itemWidth, itemHeight);
        
        _layout.minimumInteritemSpacing = spaceItem;
        _layout.minimumLineSpacing = spaceItem;
        
        _layout.sectionInset = UIEdgeInsetsMake(0, spaceEdge, spaceEdge, spaceEdge);
        
        _layout.headerReferenceSize = CGSizeMake(0, 0);
        _layout.footerReferenceSize = CGSizeMake(0, 0);
    }
    return _layout;
}

- (NSMutableArray <QX9_GCWithdrawItemModel_MY7 *> *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}
- (NSMutableArray <QX9_GCWithdrawItemModel_MY7 *> *)sharedataArr {
    if (!_sharedataArr) {
        _sharedataArr = [[NSMutableArray alloc] init];
    }
    return _sharedataArr;
}

@end


