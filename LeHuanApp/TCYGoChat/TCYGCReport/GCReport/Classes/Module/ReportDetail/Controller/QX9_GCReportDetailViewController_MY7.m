//
//  GCReportDetailViewController.m
//  GCReport
//
//  Created by alfie on 2022/8/2.
//

#import "QX9_GCReportDetailViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/NSDate+Extension.h>
#import "QX9_GCReportModel_MY7.h"
#import "QX9_GCReportCenterCollectionView_MY7.h"

@interface QX9_GCReportDetailViewController_MY7 ()

/** 处理状态Icon */
@property (nonatomic, strong) UIImageView        *statusImgView;

/** 处理状态文本 */
@property (nonatomic, strong) UILabel            *statusLb;

/** 处理状态描述文本 */
@property (nonatomic, strong) UILabel            *statusDetailLb;

/** 举报对象标题 */
@property (nonatomic, strong) UILabel            *targetTitleLb;

/** 举报对象 */
@property (nonatomic, strong) UILabel            *targetLb;

/** 举报原因 */
@property (nonatomic, strong) UILabel            *reasonLb;

/** 时间 */
@property (nonatomic, strong) UILabel            *timeLb;

/** 图片 */
@property (nonatomic, strong) QX9_GCReportCenterCollectionView_MY7  *collectionView;

@end

@implementation QX9_GCReportDetailViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubViews];
    [self getReportData];
}


#pragma mark - 配置UI
- (void)configSubViews {
    [self initNavigationItemWithTitle:@"举报详情" backgroundColor:UIColor.whiteColor showLine:NO];
    self.statusBarStyle = MWStatusBarStyleDarkContent;
    self.tableView.backgroundColor = GCColor_Background;
    [self configHeaderView];
    [self configContentView];
}

/// 头部，处理状态
- (void)configHeaderView {
    
    // 表头
    self.tableView.tableHeaderView = [UIView.new makeFrame:(CGRectMake(0, 0, Screen_W, 96))];

    // 容器
    UIView *containView = [[UIView.new makeBackgroundColor:UIColor.whiteColor] makeFrame:(CGRectMake(7.5, 12, Screen_W - 15, 72))];
    [containView roundCornerRadius:4 borderWidth:0 borderColor:nil];
    [self.tableView.tableHeaderView addSubview:containView];
    
    // 状态icon
    _statusImgView = UIImageView.new;
    [containView addSubview:_statusImgView];

    // 状态文本
    _statusLb = [[UILabel.new makeFont:GCFont_Regular(16)] makeTextColor:GCColor_Text1];
    [containView addSubview:_statusLb];

    // 状态描述文本
    _statusDetailLb = [[UILabel.new makeFont:GCFont_Regular(13)] makeTextColor:GCColor_Text4];
    [containView addSubview:_statusDetailLb];
    
    // 布局
    [_statusImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.left.offset(12);
        make.centerY.offset(0);
        make.width.height.offset(30);
    }];
    
    [_statusDetailLb mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.left.right.equalTo(self.statusLb);
        make.bottom.offset(-15);
    }];
}

/// 举报信息
- (void)configContentView {
    
    // 表尾
    self.tableView.tableFooterView = [UIView.new makeFrame:(CGRectMake(0, 0, Screen_W, 500))];

    // 容器
    UIView *containView = [[UIView.new makeBackgroundColor:UIColor.whiteColor] makeFrame:(CGRectMake(7.5, 0, Screen_W - 15, 255))];
    [containView roundCornerRadius:4 borderWidth:0 borderColor:nil];
    [self.tableView.tableFooterView addSubview:containView];

    // 标题
    UILabel *titleLb = [[[UILabel.new makeTextColor:GCColor_Text1] makeFont:GCFont_Regular(16)] makeText:@"举报信息"];
    [containView addSubview:titleLb];

    // 举报对象
    _targetTitleLb = [[[UILabel.new makeText:@"举报对象："] makeTextColor:GCColor_Text3] makeFont:GCFont_Regular(14)];
    [_targetTitleLb setContentHuggingPriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
    [_targetTitleLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
    [containView addSubview:_targetTitleLb];
    _targetLb = [[UILabel.new makeTextColor:GCColor_Text1] makeFont:GCFont_Regular(14)];
    [containView addSubview:_targetLb];

    // 举报原因
    _reasonLb = [[[UILabel.new makeFont:GCFont_Regular(14)] makeNumberOfLines:0] makeTextColor:GCColor_Text3];
    [containView addSubview:_reasonLb];

    // 图片
    _collectionView = [[QX9_GCReportCenterCollectionView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, 80))];
    [containView addSubview:_collectionView];

    // 时间
    _timeLb = [[UILabel.new makeFont:GCFont_Regular(14)] makeTextColor:GCColor_Text4];
    [containView addSubview:_timeLb];

    // 布局
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {

        make.left.offset(16);
        make.top.offset(12);
    }];
    
    [_targetTitleLb mas_makeConstraints:^(MASConstraintMaker *make) {

        make.left.equalTo(titleLb);
        make.top.equalTo(titleLb.mas_bottom).offset(10);
    }];

    [_targetLb mas_makeConstraints:^(MASConstraintMaker *make) {

        make.left.equalTo(self.targetTitleLb.mas_right).offset(0);
        make.top.equalTo(self.targetTitleLb);
        make.right.offset(-16);
    }];

    [_reasonLb mas_makeConstraints:^(MASConstraintMaker *make) {

        make.left.equalTo(titleLb);
        make.top.equalTo(self.targetTitleLb.mas_bottom).offset(10);
        make.right.offset(-16);
    }];

    [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {

        make.left.equalTo(titleLb);
        make.top.equalTo(self.reasonLb.mas_bottom).offset(16);
        make.width.height.offset(80);
    }];

    [_timeLb mas_makeConstraints:^(MASConstraintMaker *make) {

        make.left.equalTo(titleLb);
        make.top.equalTo(self.collectionView.mas_bottom).offset(16);
        make.bottom.offset(-14);
    }];
}


#pragma mark - UITableViewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 0;
}


#pragma mark - 请求数据
- (void)getReportData {
    __weak typeof(self) weakSelf = self;

    [[[[self.api makeHudOption:(MWProgressHudOptionAll)] makeDataClass:QX9_GCReportModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            QX9_GCReportModel_MY7 *model = response.data;
            weakSelf.data.showReddot = NO;
            weakSelf.data.status = model.status;
            weakSelf.data = response.data;
        }
        [weakSelf updateContent];
    }] getReportDetail:self.data.reportId];
}


#pragma mark - 更新内容
- (void)updateContent {
     
    self.targetLb.text = self.data.beRreportPeople;
    self.statusLb.text = self.data.displayStatus;
    // 举报原因
    NSMutableAttributedString *displayReportReason = [[NSMutableAttributedString alloc] initWithString:@"举报原因："];
    if (self.data.reportReason.length) {
        [displayReportReason appendAttributedString:[[NSAttributedString alloc] initWithString:self.data.reportReason  attributes:@{NSForegroundColorAttributeName : GCColor_Text1}]];
    }
    if (self.data.desc.length) {
        [displayReportReason appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n\n%@", self.data.desc]  attributes:@{NSForegroundColorAttributeName : GCColor_Text1}]];
    }
    self.reasonLb.attributedText = displayReportReason;
    self.timeLb.text = [NSDate stringFromTimeInterval:self.data.createTime dateFormat:GCDateFormatYMDHM];
    [self.collectionView attachData:self.data];
    if (self.data.status == GCReportStatusDone) {
        self.statusImgView.image = [GCReportModuleService imageNamed:@"report_status_done"];
        self.statusDetailLb.text = self.data.dealDesc ?: @"";

    } else {
        self.statusImgView.image = [GCReportModuleService imageNamed:@"report_status_review"];
        self.statusDetailLb.text = @"平台正在处理中，请耐心等待...";
    }
    
    // 布局
    if (!self.statusDetailLb.text.length) {
        [_statusLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.statusImgView.mas_right).offset(12);
            make.right.offset(-12);
            make.centerY.offset(0);
        }];
    } else {
        [_statusLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.statusImgView.mas_right).offset(12);
            make.right.offset(-12);
            make.top.offset(12);
        }];
    }
    
    CGFloat height = [self.reasonLb.attributedText.string sizeThatFits:(CGSizeMake(Screen_W - 15 - 32, CGFLOAT_MAX)) font:self.reasonLb.font lineBreakMode:self.reasonLb.lineBreakMode].height;
    self.tableView.tableFooterView.subviews.firstObject.height = 220 + height;
}

@end
