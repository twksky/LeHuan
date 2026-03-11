//
//  GCAudioRoomBackgroundSettingView.m
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/2.
//

#import "QX9_GCAudioRoomBackgroundSettingView_MY7.h"
#import "GCAudioRoomViewModel.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

#pragma mark - 🌺🌺 GCAudioRoomBackgroundSettingCollectionViewCell
@interface GCAudioRoomBackgroundSettingCollectionViewCell : UICollectionViewCell

/** 图片 */
@property (nonatomic, strong) UIImageView *bgImgView;
/* 选中icon */
@property(nonatomic,strong)UIImageView *selectIconImgView;

@end

@implementation GCAudioRoomBackgroundSettingCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {

        // 背景图
        _bgImgView = UIImageView.new;
        GCViewRadius(_bgImgView, 8);
        [self.contentView addSubview:_bgImgView];
        [_bgImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        
        // 选中图
        _selectIconImgView = UIImageView.new;
        _selectIconImgView.image = [GCRoomModuleService imageNamed:@"room_bg_select_icon"];
        _selectIconImgView.hidden = YES;
        
        [self.contentView addSubview:_selectIconImgView];
        [_selectIconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(16);
            make.top.mas_equalTo(3);
            make.right.mas_equalTo(-3);
        }];
    }
    return self;
}

@end


@interface QX9_GCAudioRoomBackgroundSettingView_MY7()<UICollectionViewDelegate, UICollectionViewDataSource>

/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 保存 */
@property(nonatomic,strong)UIButton *saveBtn;
/** CollectionView */
@property (nonatomic, strong) UICollectionView   *collectionView;
/** 数据源 */
@property (nonatomic, strong) NSMutableArray *dataSource;

/* 当前选中的背景图index */
@property(nonatomic,assign)NSInteger selectBgIndex;
/* 最开始选中的背景图index */
@property(nonatomic,assign)NSInteger originBgIndex;
@end

@implementation QX9_GCAudioRoomBackgroundSettingView_MY7

#pragma mark - 绑定数据
/// 设置默认选中图片索引
- (void)attachDataWithImageIndex:(NSInteger)imageIndex{
    self.selectBgIndex = imageIndex;
    self.originBgIndex = imageIndex;
    [self.collectionView reloadData];
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    
    // 标题
    [self addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(20);
        make.top.offset(16);
        make.height.mas_equalTo(22);
    }];
    // 按钮
    [self addSubview:self.saveBtn];
    [self.saveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(50, 30));
        make.right.mas_equalTo(-12);
        make.top.mas_equalTo(9);
    }];
    // 列表
    [self collectionView];
}

#pragma mark - lazy
/// 标题
- (UILabel *)titLab {
    if (!_titLab) {
        _titLab = [[UILabel.new makeFont:GCFont_Regular(11)] makeTextColor:GCColor_Text4];
        _titLab.text = @"房间背景";
    }
    return _titLab;
}

-(UIButton *)saveBtn{
    if (!_saveBtn) {
        _saveBtn = [UIButton new];
        [_saveBtn setTitle:@"保存" forState:UIControlStateNormal];
        [_saveBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_saveBtn setBackgroundColor:GCColor_Main];
        _saveBtn.titleLabel.font = GCFont_Regular(14);
        GCViewRadius(_saveBtn, 8);
        [_saveBtn addTarget:self action:@selector(saveClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _saveBtn;
}

/// collectionView
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 10;
        layout.itemSize = CGSizeMake(66, 100);
        layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 54, Screen_W, 100) collectionViewLayout:layout];
        [_collectionView registerClass:GCAudioRoomBackgroundSettingCollectionViewCell.class forCellWithReuseIdentifier:@"GCAudioRoomBackgroundSettingCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = UIColor.whiteColor;
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.contentInset = UIEdgeInsetsMake(0,16, 0, 0);
        [self addSubview:_collectionView];
    }
    return _collectionView;
}

-(NSMutableArray *)dataSource{
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
        for (int i = 0; i < 3; i ++) {
            NSString *imgName = [NSString stringWithFormat:@"room_bg_%d",i];
            [_dataSource addObject:imgName];
        }
    }
    return _dataSource;
}

#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCAudioRoomBackgroundSettingCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCAudioRoomBackgroundSettingCollectionViewCell" forIndexPath:indexPath];
    NSString *imgUrl = self.dataSource[indexPath.row];
    cell.bgImgView.image = [GCRoomModuleService imageNamed:imgUrl];
    cell.selectIconImgView.hidden = indexPath.row == self.selectBgIndex ? NO : YES;
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    self.selectBgIndex = indexPath.row;
    [self.collectionView reloadData];
    
    if ([self.delegate respondsToSelector:@selector(backgroundSettingView:didSelectedBackgroundImage:imageIndex:originIndex:)]) {
        [self.delegate backgroundSettingView:self didSelectedBackgroundImage:[NSString stringWithFormat:@"room_bg_%ld",self.selectBgIndex] imageIndex:self.selectBgIndex originIndex:self.originBgIndex];
    }
}

#pragma mark - action
// 保存
-(void)saveClicked:(UIButton *)button{
    if ([self.delegate respondsToSelector:@selector(backgroundSettingView:saveBackgroundImage:imageIndex:originIndex:)]) {
        [self.delegate backgroundSettingView:self saveBackgroundImage:[NSString stringWithFormat:@"room_bg_%ld",self.selectBgIndex] imageIndex:self.selectBgIndex originIndex:self.originBgIndex];
    }
}
@end
