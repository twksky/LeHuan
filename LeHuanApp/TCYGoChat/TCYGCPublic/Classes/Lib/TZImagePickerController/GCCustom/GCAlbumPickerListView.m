//
//  GCAlbumPickerListView.m
//  GCPublic
//
//  Created by HuanZheng on 2022/3/25.
//

#import "GCAlbumPickerListView.h"
#import "TZAssetCell.h"
#import "TZImageManager.h"
#import "UIView+TZLayout.h"

@interface GCAlbumPickerListView ()<UITableViewDelegate, UITableViewDataSource, PHPhotoLibraryChangeObserver>
@property (nonatomic, strong) UITableView *albumTableView;
@property (nonatomic, strong) NSMutableArray *albumArray;
@property (nonatomic, strong) UIView *bgView;
@end

@implementation GCAlbumPickerListView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.bgView];
        [self addSubview:self.albumTableView];
        if ([[TZImageManager manager] authorizationStatusAuthorized] || [[UIDevice currentDevice] systemVersion].floatValue < 15.0) {
            [[PHPhotoLibrary sharedPhotoLibrary] registerChangeObserver:self];
        }
        [self getAlbumData];
    }
    return self;
}

- (void)show {
    self.hidden = NO;
    self.maskView.alpha = 0;
    self.albumTableView.tz_height = 0;
    [UIView animateWithDuration:0.3 animations:^{
        self.maskView.alpha = 0.3;
        self.albumTableView.tz_height = 300.f;
    } completion:^(BOOL finished) {
        [self.albumTableView scrollsToTop];
    }];
}

- (void)hide {
    [UIView animateWithDuration:0.3 animations:^{
        self.maskView.alpha = 0.f;
        self.albumTableView.tz_height = 0.f;
    }];
    self.hidden = YES;
}

- (void)bgTapAction {
    [self hide];
    if (self.delegate && [self.delegate respondsToSelector:@selector(didDismissByTapBgView)]) {
        [self.delegate didDismissByTapBgView];
    }
}

/// 获取相册组信息
- (void)getAlbumData {
    if (![[TZImageManager manager] authorizationStatusAuthorized]) {
        return;
    }
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        [[TZImageManager manager] getAllAlbumsWithFetchAssets:YES completion:^(NSArray<TZAlbumModel *> *models) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.albumArray = [NSMutableArray arrayWithArray:models];
                [self.albumTableView reloadData];
                //暂时不处理
//                for (TZAlbumModel *albumModel in self.albumArray) {
//                    albumModel.selectedModels = imagePickerVc.selectedModels;
//                }
            });
        }];
    });
}

#pragma mark - PHPhotoLibraryChangeObserver

- (void)photoLibraryDidChange:(PHChange *)changeInstance {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self getAlbumData];
    });
}

#pragma mark - UITableViewDelegate  && UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.albumArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TZAlbumCell *cell = [tableView dequeueReusableCellWithIdentifier:@"TZAlbumCell"];
    if (@available(iOS 13.0, *)) {
        cell.backgroundColor = UIColor.tertiarySystemBackgroundColor;
    }
    cell.model = self.albumArray[indexPath.row];
    cell.albumCellDidLayoutSubviewsBlock = ^(TZAlbumCell *cell, UIImageView *posterImageView, UILabel *titleLabel) {
        cell.backgroundColor = UIColor.blackColor;
        posterImageView.frame = CGRectMake(20, 5, 50, 50);
        posterImageView.layer.masksToBounds = YES;
        posterImageView.layer.cornerRadius = 4.f;
        
        titleLabel.textColor = UIColor.whiteColor;
    };
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row >= self.albumArray.count) {
        return;
    }
    TZAlbumModel *model = [self.albumArray objectAtIndex:indexPath.row];
    if (self.delegate && [self.delegate respondsToSelector:@selector(didSelectAlbum:)]) {
        [self.delegate didSelectAlbum:model];
    }
    [self hide];
}

#pragma mark - Getter

- (UITableView *)albumTableView {
    if (!_albumTableView) {
        _albumTableView = [[UITableView alloc] initWithFrame:(CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, 280)) style:UITableViewStylePlain];
        _albumTableView.delegate = self;
        _albumTableView.dataSource = self;
        _albumTableView.backgroundColor = UIColor.blackColor;
        _albumTableView.sectionHeaderHeight = 0.001;
        _albumTableView.sectionFooterHeight = 0.001;
        _albumTableView.showsVerticalScrollIndicator = NO;
        [self addSubview:_albumTableView];
        _albumTableView.tableFooterView = [UIView new];
        if (@available(iOS 11.0, *)) {
            _albumTableView.estimatedRowHeight = 0;
            _albumTableView.estimatedSectionHeaderHeight = 0;
            _albumTableView.estimatedSectionFooterHeight = 0;
            _albumTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _albumTableView.sectionHeaderTopPadding = 0;
            }
        }
        [_albumTableView registerClass:[TZAlbumCell class] forCellReuseIdentifier:@"TZAlbumCell"];
    }
    return _albumTableView;
}

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
        _bgView.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.3];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bgTapAction)];
        [_bgView addGestureRecognizer:tapGesture];
    }
    return _bgView;
}

@end
