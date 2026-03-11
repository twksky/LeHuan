//
//  GCChatCardView.m
//  GCIM
//
//  Created by 轻风 on 2022/1/18.
//

#import "QX9_GCChatCardView_MY7.h"
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/MWDataSync+Extension.h>

typedef NS_ENUM(NSUInteger, GCChatCardViewLineTag) {
    GCChatCardViewLineTag_Auth = 1000, ///<认证行
    GCChatCardViewLineTag_Local,
    GCChatCardViewLineTag_Detail,
    GCChatCardViewLineTag_Photo
};

@interface QX9_GCChatCardView_MY7 ()

@property (nonatomic, strong) UIView *bgView;

///真人认证
@property (nonatomic, strong) UIButton *realAuthBtn;
///实名认证
@property (nonatomic, strong) UIButton *idAuthBtn;
///位置
@property (nonatomic, strong) UIButton *localBtn;
///照片src数组
@property (nonatomic, strong) NSMutableArray *srcArray;

@end

@implementation QX9_GCChatCardView_MY7


- (UIButton *)realAuthBtn {
    if (!_realAuthBtn) {
        _realAuthBtn = [UIButton new];
        [_realAuthBtn setImage:[GCIMModuleService imageNamed:@"im_chat_card_realauth"] forState:UIControlStateNormal];
        [_realAuthBtn setBackgroundColor:GCColorFromString(@"#F7F2FF")];
        [_realAuthBtn setTitle:@"真人" forState:UIControlStateNormal];
        [_realAuthBtn setTitleColor:GCColorFromString(@"#9761FF") forState:UIControlStateNormal];
        _realAuthBtn.titleLabel.font = GCFont_Bold(11);//Alibaba PuHuiTi  缺字体???
        [_realAuthBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
        [_realAuthBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 1, 0, 0)];
        [_realAuthBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
    }
    return _realAuthBtn;
}

- (UIButton *)idAuthBtn {
    if (!_idAuthBtn) {
        _idAuthBtn = [UIButton new];
        [_idAuthBtn setImage:[GCIMModuleService imageNamed:@"im_chat_card_idauth"] forState:UIControlStateNormal];
        [_idAuthBtn setBackgroundColor:GCColorFromString(@"#EFF7FF")];
        [_idAuthBtn setTitle:@"已实名" forState:UIControlStateNormal];
        [_idAuthBtn setTitleColor:GCColorFromString(@"#2CA0F3") forState:UIControlStateNormal];
        _idAuthBtn.titleLabel.font = GCFont_Bold(11);//Alibaba PuHuiTi  缺字体???
        [_idAuthBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
        [_idAuthBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 1, 0, 0)];
        [_idAuthBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
    }
    return _idAuthBtn;
}

- (UIButton *)localBtn {
    if (!_localBtn) {
        _localBtn = [UIButton new];
        [_localBtn setBackgroundColor:UIColor.whiteColor];
        [_localBtn setContentEdgeInsets:UIEdgeInsetsMake(3, 12, 3, 12)];
        [_localBtn roundCornerRadius:11 borderWidth:0 borderColor:nil];
        _localBtn.userInteractionEnabled = NO;

    }
    return _localBtn;
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
        
    }
    return self;
}

- (void)configSubviews {
    self.bgView = [[UIView alloc] initWithFrame:CGRectMake(16, 10, Screen_W - 32,162)];
    self.bgView.backgroundColor = [UIColor whiteColor];
    [self.bgView roundCornerRadius:8 borderWidth:0 borderColor:nil];
    [self addSubview:self.bgView];
    
    UIImageView * bgImageView = [[UIImageView alloc] initWithFrame:self.bgView.bounds];
    bgImageView.image = [UIImage mwui_imageWithGradientColors:@[GCColorFromStringA(@"#B75CFF", 0.5),GCColorFromStringA(@"#B75CFF", 0.0)] type:MWUIImageGradientTypeVertical locations:nil size:self.bgView.size cornerRadiusArray:nil];
    [self.bgView addSubview:bgImageView];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickUserInfo)];
    UIView *authBg = [[UIView alloc] initWithFrame:CGRectMake(0, 16, self.bgView.width, 22)];
    [authBg addGestureRecognizer:tap];
    authBg.tag = GCChatCardViewLineTag_Auth;
    [self.bgView addSubview:authBg];
    [self createIconImg:[GCIMModuleService imageNamed:@"im_chat_card_auth"] title:@"认证状态: " bgView:authBg];
    
    [authBg addSubview:self.realAuthBtn];
    [authBg addSubview:self.idAuthBtn];
    
    [self.realAuthBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(92);
        make.centerY.offset(0);
        make.height.mas_equalTo(22);
        make.width.mas_greaterThanOrEqualTo(56);
    }];
    
    [self.idAuthBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(154);
        make.centerY.offset(0);
        make.height.mas_equalTo(22);
        make.width.mas_greaterThanOrEqualTo(67);
    }];

    
    UIView *localBg = [[UIView alloc] initWithFrame:CGRectMake(0, 48, self.bgView.width, 22)];
    [localBg addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickUserInfo)]];
    localBg.tag = GCChatCardViewLineTag_Local;
    [self.bgView addSubview:localBg];
    [self createIconImg:[GCIMModuleService imageNamed:@"im_chat_card_local"] title:@"所在城市: " bgView:localBg];

    [localBg addSubview:self.localBtn];
    [self.localBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(94);
        make.height.mas_equalTo(22);
        make.centerY.mas_equalTo(0);
    }];
    
    
    UIView *detailBg = [[UIView alloc] initWithFrame:CGRectMake(0, 80, self.bgView.width, 22)];
    [detailBg addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickUserInfo)]];
    detailBg.tag = GCChatCardViewLineTag_Detail;
    [self.bgView addSubview:detailBg];
    [self createIconImg:[GCIMModuleService imageNamed:@"im_chat_card_ziliao"] title:@"基本资料: " bgView:detailBg];

    UIView *photoBg = [[UIView alloc] initWithFrame:CGRectMake(0, 112, self.bgView.width, 34)];
    photoBg.tag = GCChatCardViewLineTag_Photo;
    [self.bgView addSubview:photoBg];
    [self createIconImg:[GCIMModuleService imageNamed:@"im_chat_card_photo"] title:@"她的美照: " bgView:photoBg];
    
    
}

- (void)createIconImg:(UIImage *)img title:(NSString *)title bgView:(UIView *)bgView {
    UIImageView *iconImgV = [UIImageView new];
    iconImgV.image = img;
    [bgView addSubview:iconImgV];
    
    UILabel *lab = [UILabel new];
    lab.font = GCFont_Regular(12);
    if (bgView.tag == GCChatCardViewLineTag_Photo) {
        lab.tag = 123456;
    }
    lab.textColor = GCColor_Text1;
    lab.text = title;
    [bgView addSubview:lab];
    
    [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.centerY.equalTo(lab.mas_centerY);
        make.width.height.mas_equalTo(14);
    }];
    
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconImgV.mas_right).offset(2);
        make.top.offset(0);
        make.height.mas_equalTo(22);
        make.width.mas_equalTo(60);
    }];
}

///监听user变化
- (void)addObserverWithUser:(GCUserModel *)data  {
    WeakSelf(self);
    [MWDataSync removeObserver:self object:data];
    [MWDataSync addObserver:self object:data syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakself attachData:object];
            if (weakself.delegate && [weakself.delegate respondsToSelector:@selector(didUpdate)]) {
                [weakself.delegate didUpdate];
            }
        });
    }];
}

- (void)attachData:(GCUserModel *)data {
    [self addObserverWithUser:data];
    
    self.realAuthBtn.hidden = !data.realAuth;
    self.idAuthBtn.hidden = !data.idAuth;
    CGFloat idAuthBtnLeft = 94;
    if (data.realAuth) {
        idAuthBtnLeft = 156;
    }
    [self.idAuthBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.offset(idAuthBtnLeft);
    }];
    
    UIView *authBgView = [self.bgView viewWithTag:GCChatCardViewLineTag_Auth];
    UIView *localBgView = [self.bgView viewWithTag:GCChatCardViewLineTag_Local];
    UIView *detailBgView = [self.bgView viewWithTag:GCChatCardViewLineTag_Detail];
    UIView *photoBgView = [self.bgView viewWithTag:GCChatCardViewLineTag_Photo];
    localBgView.hidden = data.loc.city.length == 0;
    CGFloat localHeight = 32;
    if (data.loc.city.length == 0) {
        localHeight = 0;
    }
    if (!data.realAuth && !data.idAuth) {
        authBgView.hidden = YES;
        localBgView.y = 16;
        detailBgView.y = 16 + localHeight;
        photoBgView.y = 48 + localHeight;
        self.height = 128 + localHeight;
        self.bgView.height = 98 + localHeight;
    } else {
        authBgView.hidden = NO;
        self.height = 160 + localHeight;
        authBgView.y = 16;
        localBgView.y = 48;
        detailBgView.y = 48 + localHeight;
        photoBgView.y = 80+ localHeight;
        self.bgView.height = 130 + localHeight;
    }

    if (data.loc.city.length) {
        NSString *strLocal = data.loc.city;
        if (data.distance > 0) {
            
            if (data.distance < 10) {
                strLocal = [NSString stringWithFormat:@"%@(距离0.01km)",strLocal];
            } else {
                strLocal = [NSString stringWithFormat:@"%@(距离%.2fkm)",strLocal,data.distance/1000.0];
            }
        }
        
        NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:strLocal attributes:@{NSForegroundColorAttributeName:GCColor_Text4,NSFontAttributeName:GCFont_Regular(12)}];
        
        NSRange range = [strLocal rangeOfString:data.loc.city];
        [attrStr setAttributes:@{NSForegroundColorAttributeName:GCColor_Text1,NSFontAttributeName:GCFont_Regular(12)} range:range];
        [self.localBtn setAttributedTitle:attrStr forState:UIControlStateNormal];
    }
    self.localBtn.hidden = !data.loc.city.length;
    
    NSMutableArray * detailArray = [NSMutableArray new];
    if (data.birthDay > 0) {
        int64_t birthDay = data.birthDay;
        NSString *age = [NSDate getAgeWithTimeStap:birthDay];
        [detailArray addObject:[NSString stringWithFormat:@"%@岁",age]];
    }
    if (data.profession.length) {
        [detailArray addObject:[data.profession gc_getShowProfession]];
    }
    if (data.height > 0) {
        [detailArray addObject:[NSString stringWithFormat:@"%dcm",data.height]];
    }
    
    UIView *detailBg = [self viewWithTag:GCChatCardViewLineTag_Detail];
    for (UIView *subV in detailBg.subviews) {
        if (subV.tag >= 200 && subV.tag < 300) {
            [subV removeFromSuperview];
        }
    }
    for (int i = 0; i < detailArray.count; i ++) {
        NSString *strTitle = detailArray[i];
        
        UIButton *btn = [UIButton new];
        btn.tag = 200 +i;
        [btn setTitle:strTitle forState:UIControlStateNormal];
        [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        btn.titleLabel.font = GCFont_Regular(12);
        btn.backgroundColor = [UIColor whiteColor];
        btn.userInteractionEnabled = NO;
        [btn roundCornerRadius:11 borderWidth:0 borderColor:nil];
        [btn setContentEdgeInsets:UIEdgeInsetsMake(3, 12, 3, 12)];
        [detailBg addSubview:btn];
        if (i == 0) {
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(94);
                make.centerY.offset(0);
                make.height.mas_equalTo(22);
            }];
        } else {
            UIButton *preBtn = [detailBg viewWithTag:200+i - 1];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(preBtn.mas_right).offset(6);
                make.centerY.offset(0);
                make.height.mas_equalTo(22);
            }];
        }
    }
    UILabel *lab = [photoBgView viewWithTag:123456];
    if (data.gender == GCGenderTypeMale) {
        lab.text = @"他的美照: ";
    } else {
        lab.text = @"她的美照: ";
    }
    
    if (self.srcArray.count <= 0) {
        //[self requestPhotoWithUser:data];
        [self requestAlbumRequestData:data];
    }
    
}


- (void)updateAlbum:(NSArray *)pictures
{
    [self.srcArray removeAllObjects];
    [self.srcArray addObjectsFromArray:pictures];
    [self configPhotoArray:self.srcArray];
}

- (void)configPhotoArray:(NSArray *)array {
            

    UIView *photoBg = [self viewWithTag:GCChatCardViewLineTag_Photo];
    for (UIView *subV in photoBg.subviews) {
        if (subV.tag >= 300 && subV.tag < 400) {
            [subV removeFromSuperview];
        }
    }

    for (int i = 0; i < MIN(4, array.count); i ++) {
        NSString *src = array[i];
        
        UIButton *btn = [UIButton new];
        btn.tag = 300 +i;
        [btn addTarget:self action:@selector(imageClickAction:) forControlEvents:UIControlEventTouchUpInside];
        [btn sd_setImageWithURL:[NSURL URLWithString:[src gc_imageUrlWithQuality:20]] forState:UIControlStateNormal];
        [btn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        btn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        [photoBg addSubview:btn];
        if (i == 0) {
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.offset(0);
                make.left.offset(94);
                make.width.height.mas_equalTo(34);
            }];
        } else {
            UIButton *preBtn = [photoBg viewWithTag:300+i - 1];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.offset(0);
                make.left.equalTo(preBtn.mas_right).offset(6);
                make.width.height.mas_equalTo(34);
            }];
        }
    }

}



/// 获取相册数据
- (void)requestAlbumRequestData:(GCUserModel *)user {
    
    if (!user) {
        return;
    }
    __weak typeof(self) weakSelf = self;
    
    [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            NSArray *array = nil;
            if ([response.data isKindOfClass:NSDictionary.class]) {
                NSDictionary *ret = (NSDictionary *)response.data;
                array = [ret objectForKey:@"list"];
            }
            weakSelf.srcArray = [NSMutableArray new];
            /*
            if (user.avatar.length) {
                [weakSelf.srcArray addObject:user.avatar];
            }*/
            if (array && [array isKindOfClass:NSArray.class]) {
                for (NSDictionary *dic in array) {
                    [weakSelf.srcArray addObject:[dic valueForKey:@"src"]];
                }
            }
            [weakSelf configPhotoArray:weakSelf.srcArray];
        } else {
            MWToast.showMsg(response.msg);
        }
        
    }]makeDataKeyPath:@"data.list"]getPhotoListWithPos:0 size:4 userId:user.userId];

}

- (void)requestPhotoWithUser:(GCUserModel *)user {
    if (!user) {
        return;
    }
    __weak typeof(self) weakSelf = self;
    //获取照片墙数据
    [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSArray *array = nil;
            if ([response.data isKindOfClass:NSDictionary.class]) {
                NSDictionary *ret = (NSDictionary *)response.data;
                array = [ret objectForKey:@"list"];
            }
            weakSelf.srcArray = [NSMutableArray new];
            if (user.avatar.length) {
                [weakSelf.srcArray addObject:user.avatar];
            }
            if (array && [array isKindOfClass:NSArray.class]) {
                for (NSDictionary *dic in array) {
                    [weakSelf.srcArray addObject:[dic valueForKey:@"src"]];
                }
            }
            [weakSelf configPhotoArray:weakSelf.srcArray];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeDataKeyPath:@"data.list"] getRealPhotoListWithUserId:user.userId];
}





/// 点击用户详情
- (void)clickUserInfo {
    if (self.delegate && [self.delegate respondsToSelector:@selector(didSelectedCardView:)]) {
        [self.delegate didSelectedCardView:self];
    }
}

/// 图片点击
- (void)imageClickAction:(UIButton *)sender {
    NSUInteger index = sender.tag - 300;
    if (self.delegate && [self.delegate respondsToSelector:@selector(didSelectedImageIndex:srcArray:cardView:)]) {
        [self.delegate didSelectedImageIndex:index srcArray:self.srcArray cardView:self];
    }
}

/// 获取转场动画view
- (UIView *)getImageTransitionViewWithIndex:(NSUInteger)index {
    UIView *view = [self.bgView viewWithTag:300+index];
    return view;
}


@end
