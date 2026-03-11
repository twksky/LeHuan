//
//  QX9_KnapsackSegmentVIew_MY7.m
//  GCMine
//
//  Created by Apple on 2023/7/10.
//

#import "QX9_GCKnapsackSegmentView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCKnapsackSegmentModel_MY7.h"

@interface QX9_GCKnapsackSegmentView_MY7 ()<UICollectionViewDelegate, UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (nonatomic,strong)UICollectionView *collectionView;

@property (nonatomic,strong)NSArray *datas;

@property (nonatomic, assign)NSUInteger currentIndex;

@end

@implementation QX9_GCKnapsackSegmentView_MY7


- (void)dealloc
{
    GCLog(@"-------------- KnapsackSegmentView dealloc ------------")
}

- (instancetype)init
{
    self = [super init];
    if(self){
        [self setupUI];
    }
    return self;
}

- (void)setupUI
{
    self.backgroundColor = UIColor.whiteColor;
    [self addSubview:self.collectionView];
    
    
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
}

#pragma mark - Getter

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 9;
        layout.minimumInteritemSpacing = 9;
       // CGFloat width = (Screen_W) / 4;
        CGFloat width = (Screen_W - 16 * 2 - 9 * 3) / 4;
        CGFloat height = knapsackSegmentViewHeight;
        layout.itemSize = CGSizeMake(width, height);
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 100) collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor whiteColor];
        _collectionView.hidesFooterWhenNoMoreData = YES;
        
        [_collectionView registerClass:[QX9_KnapsackSegmentCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_KnapsackSegmentCell_MY7 class])];
    }
    return _collectionView;
}

- (NSArray *)datas
{
    if(!_datas){
        QX9_GCKnapsackSegmentModel_MY7 *model = [[QX9_GCKnapsackSegmentModel_MY7 alloc] init];
        model.title = @"全部";
        model.type = KnapsackType_All;
        model.iconImageName = @"knapsack_all";
        model.checked = YES;
        
        
        QX9_GCKnapsackSegmentModel_MY7 *model1 = [[QX9_GCKnapsackSegmentModel_MY7 alloc] init];
        model1.title = @"会员";
        model1.type = KnapsackType_Member;
        model1.iconImageName = @"knapsack_member";
        
        QX9_GCKnapsackSegmentModel_MY7 *model2 = [[QX9_GCKnapsackSegmentModel_MY7 alloc] init];
        model2.title = @"礼物";
        model2.type = KnapsackType_Gift;
        model2.iconImageName = @"knapsack_gift";
        
        QX9_GCKnapsackSegmentModel_MY7 *model3 = [[QX9_GCKnapsackSegmentModel_MY7 alloc] init];
        model3.title = @"道具";
        model3.type = KnapsackType_Prop;
        model3.iconImageName = @"knapsack_prop";

        _datas = @[model,model1,model2,model3];
        
    }
    return _datas;
}

#pragma mark - UICollectionViewDelegate, UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.datas.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCKnapsackSegmentModel_MY7 *item = self.datas[indexPath.item];
    if (!item) {
        return UICollectionViewCell.new;
    }
    QX9_KnapsackSegmentCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(QX9_KnapsackSegmentCell_MY7.class) forIndexPath:indexPath];
   // [cell reloadWithIconUrl:item.staticSrc name:item.name coinCount:item.coin / 100 bagNum:0];
    [cell updateItemsCell:item];
    
    return cell;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0,16,0,16);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    [self reloadCollectionView:indexPath.item];
    if(self.itemClickBlk) self.itemClickBlk(indexPath.item);
}


- (void)setSegmentIndex:(NSInteger)index
{
    [self reloadCollectionView:index];
}


- (void)reloadCollectionView:(NSInteger)index
{
    QX9_GCKnapsackSegmentModel_MY7 *oldModel = self.datas[_currentIndex];
    oldModel.checked = NO;
    
    _currentIndex = index;
    
    
    QX9_GCKnapsackSegmentModel_MY7 *currentModel = self.datas[_currentIndex];
    currentModel.checked = YES;
    
    [self.collectionView reloadData];
}




@end


#pragma mark -segmentCell

@interface QX9_KnapsackSegmentCell_MY7 ()


@property (nonatomic, strong)UIImageView *iconView;

@property (nonatomic, strong)UILabel *titleLabel;

@property (nonatomic ,strong) UIImageView *boxImgView;


@end

@implementation QX9_KnapsackSegmentCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentView.backgroundColor = UIColor.whiteColor;
        [self configUI];
       
    }
    return self;
}


- (void)configUI
{
    [self.contentView addSubview:self.boxImgView];
    [self.contentView addSubview:self.iconView];
    [self.contentView addSubview:self.titleLabel];
    
    CGFloat imgH = 30;
    
    [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(15);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.width.height.equalTo(@(imgH));
    }];
    
//    [self.boxImgView mas_makeConstraints:^(MASConstraintMaker *make) {
//       // make.top.equalTo(self.contentView.mas_top).offset(10);
//        make.centerX.equalTo(self.iconView.mas_centerX);
//        make.centerY.equalTo(self.iconView.mas_centerY);
//        make.width.height.equalTo(@(imgH +8));
//    }];
    
    [self.boxImgView mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(self.contentView.mas_top).offset(10);
        make.bottom.equalTo(self.contentView.mas_bottom);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(2));
    }];
    
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconView.mas_bottom).offset(10);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(16));
    }];
    
}

- (void)updateItemsCell:(QX9_GCKnapsackSegmentModel_MY7 *)model
{
    //self.iconView.backgroundColor = UIColor.blueColor;
    self.iconView.image = [GCMineModuleService imageNamed:model.iconImageName];
    self.boxImgView.hidden = !model.checked;
    self.titleLabel.text = model.title;
    
    self.titleLabel.textColor = model.checked ? GCColor_Text1 :GCColor_Text3;
}

#pragma mark - Getter

//- (UIImageView *)boxImgView
//{
//    if(!_boxImgView){
//        _boxImgView = UIImageView.new;
//
//        _boxImgView.backgroundColor = UIColor.clearColor;
//        _boxImgView.layer.cornerRadius = 6;
//        _boxImgView.layer.borderColor = [UIColor colorWithRed:235/255.0f green:50/255.0f blue:35/255.0f alpha:1.0f].CGColor;
//        _boxImgView.layer.borderWidth = 2.0f;
//        _boxImgView.clipsToBounds = YES;
//    }
//    return _boxImgView;
//}

- (UIImageView *)boxImgView
{
    if(!_boxImgView){
        _boxImgView = UIImageView.new;
        
        _boxImgView.backgroundColor = [UIColor colorWithRed:235/255.0f green:50/255.0f blue:35/255.0f alpha:1.0f];
        _boxImgView.layer.cornerRadius = 1.0f;
        /*
        _boxImgView.layer.cornerRadius = 6;
        _boxImgView.layer.borderColor = [UIColor colorWithRed:235/255.0f green:50/255.0f blue:35/255.0f alpha:1.0f].CGColor;
        _boxImgView.layer.borderWidth = 2.0f;
        _boxImgView.clipsToBounds = YES;*/
    }
    return _boxImgView;
}


- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}


- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(14);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

@end



