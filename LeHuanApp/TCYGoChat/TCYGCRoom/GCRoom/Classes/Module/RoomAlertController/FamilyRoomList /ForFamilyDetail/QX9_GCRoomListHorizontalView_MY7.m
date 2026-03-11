//
//  GCRoomListHorizontalView.m
//  GCRoom
//
//  Created by xqh on 2022/4/26.
//

#import "QX9_GCRoomListHorizontalView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCAudioRoomViewController_MY7.h"
#import "QX9_GCRoomModel_MY7.h"

@interface QX9_GCRoomListHorizontalView_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource>

@property (nonatomic, strong) UICollectionView *collectionView;

@end

@implementation QX9_GCRoomListHorizontalView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    self.collectionView.updatePageStateWhenReload = YES;
    self.collectionView.makePageState(MWPageStateEmptyData).image([GCRoomModuleService imageNamed:@"room_list_grayEmpty_62"]).title(@"暂无语聊房哦～").titleColor(GCColorFromString(@"#DBDBDD")).image_space_title(0).font(GCFont_Regular(12));

}

- (void)setDataSource:(NSArray *)dataSource {
    _dataSource = dataSource;
    if (!dataSource.count) {
        [_collectionView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(84);
        }];
    } else {
        id firstItem = dataSource[0];
        if (![firstItem isKindOfClass:QX9_GCRoomModel_MY7.class]) {
            _dataSource = [NSArray yy_modelArrayWithClass:QX9_GCRoomModel_MY7.class json:dataSource];
        }
        [_collectionView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(74);
        }];
    }
    [self.collectionView reloadData];
}

#pragma mark - collection

#pragma mark - UICollectionViewDelegate, UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {

    QX9_GCRoomModel_MY7 *item = self.dataSource[indexPath.row];
    if (!item) {
        UICollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(UICollectionViewCell.class) forIndexPath:indexPath];
        return cell;
    }
    GCRoomListHorizontalCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(GCRoomListHorizontalCell.class) forIndexPath:indexPath];
    [cell attachData:item];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {

    QX9_GCRoomModel_MY7 *model = self.dataSource[indexPath.row];
    [GCRoomModuleService enterAudioRoom:model.roomId mode:GCRoomModeFamily completion:nil];
    //    if (self.didSelectHandler) self.didSelectHandler(model);
}

#pragma mark - lazy

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.itemSize = CGSizeMake(136, 74);
        layout.sectionInset = UIEdgeInsetsMake(0, 16, 0, 0);
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        //        _collectionView.hidesFooterWhenNoMoreData = YES;
        [_collectionView registerClass:[GCRoomListHorizontalCell class] forCellWithReuseIdentifier:NSStringFromClass([GCRoomListHorizontalCell class])];
        [_collectionView registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:NSStringFromClass([UICollectionViewCell class])];
        [self addSubview:_collectionView];
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.bottom.offset(0);
            make.height.mas_equalTo(84);
        }];
    }
    return _collectionView;
}
@end



@implementation GCRoomListHorizontalCell

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    [self.contentView addSubview:self.roomAvatarImgV];
    [self.contentView addSubview:self.roomName];
    [self.contentView addSubview:self.permissBtn];

    [self.roomAvatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(0);
        make.width.height.mas_equalTo(50);
        make.centerY.offset(0);
    }];

    [self.roomName mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.roomAvatarImgV.mas_right).offset(8);
        make.top.equalTo(self.roomAvatarImgV.mas_top);
        make.right.offset(0);
    }];
    
    [self.permissBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.roomAvatarImgV.mas_right).offset(8);
        make.bottom.equalTo(self.roomAvatarImgV.mas_bottom).offset(4);
    }];
    
    [self.voiceAniView playWithCompletion:^(BOOL) {
            
    }];
}

- (void)attachData:(QX9_GCRoomModel_MY7 *)roomModel {
    self.roomName.text = roomModel.name;
    [self.roomAvatarImgV sd_setImageWithURL:[NSURL URLWithString:[roomModel.coverUrl gc_imageUrlWithQuality:40]]];
    BOOL perOpen = roomModel.permission == GCRoomPermissionOpen;
    self.permissBtn.enabled = perOpen;
    if (perOpen) {
        self.permissBtn.backgroundColor = GCColorFromStringA(@"#7B3AF6", .1);
    } else {
        self.permissBtn.backgroundColor = GCColorFromString(@"#F7F7F8");
    }
}

- (MWAnimationView *)voiceAniView {
    if (!_voiceAniView) {
        _voiceAniView = [[MWAnimationView alloc] initWithFrame:self.bounds];
        [_voiceAniView setBackgroundBehavior:MWLottieBackgroundBehaviorPauseAndRestore];
        [_voiceAniView setContentMode:UIViewContentModeScaleAspectFit];
        [_voiceAniView attachFileName:@"soundWave" bundle:[GCRoomModuleService assetsBundle]];
        _voiceAniView.loopAnimationCount = -1;
        _voiceAniView.renderEngine = MWLottieRenderEngineCoreAnimation;
//        [_voiceAniView makeAnimationWithName:@"gift_combo_time" subdirectory:@"Json" bundle:[GCRoomModuleService assetsBundle]];
        _voiceAniView.backgroundColor = [UIColor clearColor];
        _voiceAniView.userInteractionEnabled = NO;
        [self addSubview:_voiceAniView];
        [_voiceAniView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.equalTo(self.roomAvatarImgV);
            make.height.mas_equalTo(25);
        }];
        
        UIImageView *imgV = [UIImageView new];
        imgV.image = [GCRoomModuleService imageNamed:@"room_list_aniBg"];
        [_voiceAniView insertSubview:imgV atIndex:0];
        [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _voiceAniView;
}

- (UIImageView *)roomAvatarImgV {
    if (!_roomAvatarImgV) {
        _roomAvatarImgV = [UIImageView new];
        _roomAvatarImgV.backgroundColor = [UIColor.lightGrayColor colorWithAlphaComponent:.5];
        [_roomAvatarImgV roundCornerRadius:6 borderWidth:0 borderColor:nil];
        _roomAvatarImgV.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _roomAvatarImgV;
}

- (UILabel *)roomName {
    if (!_roomName) {
        _roomName = [UILabel new];
        _roomName.numberOfLines = 2;
        _roomName.font = GCFont_Regular(12);
        _roomName.textColor = GCColor_Text1;
    }
    return _roomName;
}

- (UIButton *)permissBtn {
    if (!_permissBtn) {
        _permissBtn = [UIButton new];
        [_permissBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 6, 2, 6)];
        [_permissBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        _permissBtn.titleLabel.font = GCFont_Regular(10);
        _permissBtn.userInteractionEnabled = NO;
        [self.permissBtn setTitle:@"公开" forState:UIControlStateNormal];
        [self.permissBtn setTitle:@"仅家族" forState:UIControlStateDisabled];
        [self.permissBtn setTitleColor:GCColorFromStringA(@"#7B3AF6", .5) forState:UIControlStateNormal];
        [self.permissBtn setTitleColor:GCColor_Text4 forState:UIControlStateDisabled];

    }
    return _permissBtn;
}
@end
