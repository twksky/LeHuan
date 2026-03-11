//
//  GCReportCenterTableViewCell.m
//  GCReport
//
//  Created by alfie on 2022/8/2.
//

#import "QX9_GCReportCenterTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/NSDate+Extension.h>
#import "QX9_GCReportModel_MY7.h"
#import "QX9_GCReportCenterCollectionView_MY7.h"

@interface QX9_GCReportCenterTableViewCell_MY7 ()

/** 举报对象标题 */
@property (nonatomic, strong) UILabel            *targetTitleLb;

/** 举报对象 */
@property (nonatomic, strong) UILabel            *targetLb;

/** 举报原因 */
@property (nonatomic, strong) UILabel            *reasonLb;

/** 状态 */
@property (nonatomic, strong) UILabel            *statusLb;

/** 时间 */
@property (nonatomic, strong) UILabel            *timeLb;

/** 详情 */
@property (nonatomic, strong) UILabel            *detailLb;

/** 小红点 */
@property (nonatomic, strong) UIView             *reddotView;

/** 图片 */
@property (nonatomic, strong) QX9_GCReportCenterCollectionView_MY7  *collectionView;

/** 数据源 */
@property (nonatomic, strong) QX9_GCReportModel_MY7      *data;

@end


@implementation QX9_GCReportCenterTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.contentView.backgroundColor = GCColor_Background;
        
        // 容器
        UIView *containView = [UIView.new makeBackgroundColor:UIColor.whiteColor];
        [containView roundCornerRadius:4 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:containView];
        
        // 举报对象
        _targetTitleLb = [[[UILabel.new makeText:@"举报对象："] makeTextColor:GCColor_Text3] makeFont:GCFont_Regular(15)];
        [_targetTitleLb setContentHuggingPriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
        [_targetTitleLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
        [containView addSubview:_targetTitleLb];
        _targetLb = [[UILabel.new makeTextColor:GCColor_Text1] makeFont:GCFont_Regular(15)];
        [containView addSubview:_targetLb];
        
        // 状态
        _statusLb = [[UILabel.new makeFont:GCFont_Regular(15)] makeAlignment:(NSTextAlignmentRight)];
        [containView addSubview:_statusLb];

        // 举报原因
        _reasonLb = [[UILabel.new makeFont:GCFont_Regular(15)] makeTextColor:GCColorFromString(@"#2C7AEF")];
        [containView addSubview:_reasonLb];
        
        // 图片
        _collectionView = [[QX9_GCReportCenterCollectionView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, 67))];
        [containView addSubview:_collectionView];
        
        // 分割线
        UIView *lineView = [UIView.new makeBackgroundColor:GCColor_Line];
        [containView addSubview:lineView];

        // 时间
        _timeLb = [[UILabel.new makeFont:GCFont_Regular(15)] makeTextColor:GCColor_Text4];
        [containView addSubview:_timeLb];

        // 详情
        _detailLb = [[[[[UILabel.new makeFont:GCFont_Regular(13)] makeTextColor:UIColor.whiteColor] makeBackgroundColor:[UIColor colorWithRed:(189)/255.0 green:(156)/255.0 blue:(250)/255.0 alpha:(1)]] makeText:@"详情"] makeAlignment:(NSTextAlignmentCenter)];
        [_detailLb roundCornerRadius:11.5 borderWidth:0 borderColor:nil];
        [containView addSubview:_detailLb];
        
        // 小红点
        _reddotView = [UIView.new makeBackgroundColor:GCColor_Main];
        [_reddotView roundCornerRadius:4 borderWidth:0 borderColor:nil];
        [containView addSubview:_reddotView];
        
        // 布局
        [containView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(7.5);
            make.right.offset(-7.5);
            make.top.offset(10);
            make.bottom.offset(0);
        }];
        
        [_targetTitleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(16);
            make.top.offset(12);
        }];
        
        [_targetLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.targetTitleLb.mas_right).offset(2);
            make.top.equalTo(self.targetTitleLb);
            make.right.offset(-40);
        }];
        
        [_statusLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(-16);
            make.top.equalTo(self.targetTitleLb);
        }];
        
        [_reasonLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.equalTo(self.targetTitleLb.mas_bottom).offset(12);
            make.left.offset(16);
            make.right.offset(-16);
        }];
        
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(16);
            make.top.equalTo(self.reasonLb.mas_bottom).offset(17);
            make.width.height.offset(67);
        }];
        
        [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(16);
            make.right.offset(-16);
            make.height.offset(0.5);
            make.bottom.offset(-45);
        }];
        
        [_timeLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(16);
            make.bottom.offset(-11);
        }];
        
        [_detailLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(-16);
            make.width.offset(53);
            make.height.offset(23);
            make.bottom.offset(-11);
        }];
        
        [_reddotView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.equalTo(self.detailLb).offset(0);
            make.top.equalTo(self.detailLb).offset(-2);
            make.width.height.offset(8);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(QX9_GCReportModel_MY7 *)data atIndexPath:(NSIndexPath *)indexPath {
    
    self.data = data;
    self.targetLb.text = data.beRreportPeople;
    self.reasonLb.attributedText = data.displayReportReason;
    self.timeLb.text = [NSDate stringFromTimeInterval:data.createTime dateFormat:GCDateFormatYMDHM];
    [self updateReddot];
    [self updateStatus];
    [self.collectionView attachData:data];
    
    [self.KVOController unobserveAll];
    __weak typeof(self) weakSelf = self;
    [self.KVOController observe:self.data keyPath:MWProperty(self.data, showReddot) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateReddot];
    }];
    [self.KVOController observe:self.data keyPath:MWProperty(self.data, status) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateStatus];
    }];
}


#pragma mark - 更新UI
/// 更新状态
- (void)updateStatus {
    self.statusLb.text = self.data.displayStatus;
    self.statusLb.textColor = self.data.status == GCReportStatusDone ? GCColor_Text4 : GCColor_Main;
}

/// 更新小红点
- (void)updateReddot {
    self.reddotView.hidden = !self.data.showReddot;
}


@end
