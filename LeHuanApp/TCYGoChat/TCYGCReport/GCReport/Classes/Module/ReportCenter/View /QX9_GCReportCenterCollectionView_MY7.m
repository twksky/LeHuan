//
//  GCReportCenterCollectionView.m
//  GCReport
//
//  Created by alfie on 2022/8/3.
//

#import "QX9_GCReportCenterCollectionView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCReportModel_MY7.h"
#import <AFBrowser/AFBrowserViewController.h>

@interface GCReportCenterCollectionViewCell : UICollectionViewCell
/** 图片 */
@property (nonatomic, strong) UIImageView  *imgView;

@end

@implementation GCReportCenterCollectionViewCell
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.contentView.backgroundColor = UIColor.whiteColor;
        _imgView = UIImageView.new;
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
        [_imgView roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_imgView];
        [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.edges.offset(0);
        }];
    }
    return self;
}
@end


@interface QX9_GCReportCenterCollectionView_MY7 () <AFBrowserDelegate>

/** 数据源 */
@property (nonatomic, strong) QX9_GCReportModel_MY7 *data;

@end


@implementation QX9_GCReportCenterCollectionView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
    layout.minimumInteritemSpacing = 10;
    layout.minimumLineSpacing = 10;
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.itemSize = CGSizeMake(frame.size.height, frame.size.height);
    if (self = [super initWithFrame:frame collectionViewLayout:layout]) {
        [self registerClass:GCReportCenterCollectionViewCell.class forCellWithReuseIdentifier:@"GCReportCenterCollectionViewCell"];
        self.backgroundColor = UIColor.whiteColor;
        self.delegate = self;
        self.dataSource = self;
    }
    return self;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.data.images.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCReportCenterCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCReportCenterCollectionViewCell" forIndexPath:indexPath];
    [cell.imgView sd_setImageWithURL:MWURL(self.data.images[indexPath.row]) placeholderImage:PlaceholderImage_Default];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(indexPath.row).makeDelegate(self).makePageControlType(AFPageControlTypeText);
    [AFBrowserViewController.new.makeConfiguration(configuration) browse];
}

/// 绑定数据
- (void)attachData:(QX9_GCReportModel_MY7 *)data {
    self.data = data;
    [self reloadData];
    CGFloat width = data.browserItems.count * self.height + (data.browserItems.count - 1) * 10;
    [self mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.offset(width);
    }];
}


#pragma mark - AFBrowserDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInBrowser:(AFBrowserViewController *)browser  {
    return self.data.browserItems.count;
}

/// 构造item数据源
- (AFBrowserItem *)browser:(AFBrowserViewController *)browser itemForBrowserAtIndex:(NSInteger)index {
    return self.data.browserItems[index];
}

/// 返回转场的View
- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index {
    GCReportCenterCollectionViewCell *cell = (GCReportCenterCollectionViewCell *)[self cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    return cell.imgView;
}

/// 长按事件
- (void)browser:(AFBrowserViewController *)browser longPressActionAtIndex:(NSInteger)cellIndex {
    NSMutableArray *actions = [NSMutableArray arrayWithArray:@[MWAlertBrowserAction_Save]];
    [MWAlerter alertBrowserVc:browser itemIndex:cellIndex title:@"更多" actions:actions currentConversation:nil];
}

@end
