//
//  QX9_GCMineUserInfoCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineUserInfoCell_MY7.h"
#import "GCPublic.h"
#import "UIView+Gradient.h"
#import "UIButton+MWExtension.h"
#import "QX9_GCSignView_MY7.h"
#import "UIButton+Ext.h"

@interface QX9_GCMineUserInfoCell_MY7 ()

@property (nonatomic, strong)UIView *containerBg;
@property (nonatomic, strong)UIButton *editBtn;

@property (nonatomic ,strong)UIImageView *dressUpImgView;
@property (nonatomic, strong)UIImageView *avatarImgView;
@property (nonatomic, strong)UILabel *nickNameLabel;

@property (nonatomic, strong)UILabel *idLabel;
@property (nonatomic, strong)UIButton *fzBtn;
@property (nonatomic, strong)UIView *signV;
@property (nonatomic, strong)TAUserModel *user;


@end

@implementation QX9_GCMineUserInfoCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self setupUI];
    }
    return self;
}





- (void)setupUI{
    CGFloat topOffsetY = 30 + StatusBar_H;
    CGFloat imgH = 60;
    CGFloat img_nick_y = 10;
    CGFloat nickNameH = 15;
    CGFloat nick_sign_y = 10;
    CGFloat signViewH = 20;
    
    CGFloat sign_copy_y = 10;
    CGFloat copyH = 14;
    CGFloat bottomY = 10;
    CGFloat containerViewH = topOffsetY  + imgH +img_nick_y+nickNameH+nick_sign_y+signViewH+sign_copy_y+copyH+bottomY;
    
    self.containerBg.backgroundColor = [UIColor clearColor];
    [self.contentView addSubview:self.containerBg];
    [self.containerBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.contentView);
        make.height.equalTo(@(containerViewH));
    }];
    
    // 编辑资料
    [self.containerBg addSubview:self.editBtn];
    [self.editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(StatusBar_H+15);
        make.right.equalTo(self.containerBg.mas_right).offset(-0);
        make.width.equalTo(@(70));
        make.height.equalTo(@(30));
    }];
    
    // 头像
    [self.containerBg addSubview:self.avatarImgView];
    [self.containerBg addSubview:self.dressUpImgView];
    [self.containerBg addSubview:self.nickNameLabel];
    
    [self.avatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topOffsetY);
        make.centerX.offset(0);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgH));
    }];
    [self.dressUpImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.avatarImgView.mas_centerX);
        make.centerY.equalTo(self.avatarImgView.mas_centerY);
        make.width.height.equalTo(@(imgH + 15));
    }];
    
    
    [self.nickNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarImgView.mas_bottom).offset(img_nick_y);
        make.centerX.offset(0);
        make.height.equalTo(@(nickNameH));
    }];
    
    
    [self.containerBg addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nickNameLabel.mas_bottom).offset(nick_sign_y);
        make.centerX.offset(0);
        make.height.mas_equalTo(signViewH);
    }];
    
    // 复制
    [self.containerBg addSubview:self.fzBtn];
    [self.containerBg addSubview:self.idLabel];
    
    
    [self.fzBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.signV.mas_bottom).offset(sign_copy_y);
        make.left.equalTo(self.containerBg.mas_centerX).offset(30);
        make.height.equalTo(@(copyH));
        make.width.equalTo(@(28));
    }];
    
    [self.idLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.fzBtn.mas_centerY);
        make.right.equalTo(self.fzBtn.mas_left).offset(-10);
        make.height.equalTo(@(18));
    }];
    self.idLabel.textAlignment = NSTextAlignmentRight;
    
}


- (void)updateCell:(TAUserModel *)user
{
    _user = user;
    self.idLabel.text = [NSString stringWithFormat:@"ID：%@",user.account ?: @""];
    
    [self.avatarImgView sd_setImageWithURL:[NSURL URLWithString:user.avatar] placeholderImage:PlaceholderImage_Default];
    self.nickNameLabel.text = user.nickname;
    

    self.dressUpImgView.hidden = YES;
   
    
    [self updateSignView:user];
}


- (void)updateSignView:(TAUserModel *)userInfo
{
    NSMutableArray * signDataArr = [NSMutableArray array];
    //年龄性别
    if (userInfo.wealth.level > 0) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeRich),@"value": [NSString stringWithFormat:@"%@",@(userInfo.wealth.level)]}];
    }
    if (userInfo.charm.level > 0) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeFavorite),@"value": [NSString stringWithFormat:@"%@",@(userInfo.charm.level)]}];
    }
    
    QX9_GCSignView_MY7 * signNext = nil;
    [self.signV.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int i = 0; i < signDataArr.count; i ++) {
        NSDictionary * signDic = signDataArr[i];
        
        QX9_GCSignView_MY7 * signItem = [[QX9_GCSignView_MY7 alloc] init];
        [signItem setDataWithType:[signDic[@"type"] intValue] level:signDic[@"value"] iconUrl:signDic[@"iconUrl"]];
        [self.signV addSubview:signItem];
        [signItem mas_makeConstraints:^(MASConstraintMaker *make) {
            if (signNext) {
                make.left.equalTo(signNext.mas_right).offset(5);
            } else {
                make.left.offset(0);
            }
            make.bottom.offset(0);
        }];
        signNext = signItem;
        
        if (i == (signDataArr.count - 1)) {
            [signItem mas_updateConstraints:^(MASConstraintMaker *make) {
                make.right.offset(-5);
            }];
        }
    }
}

#pragma mark - getter

- (UIView *)containerBg
{
    if(!_containerBg){
        _containerBg = UIView.new;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(editInfoActions)];
        
        [_containerBg addGestureRecognizer:tap];
        
    }
    return _containerBg;
}

- (UIButton *)editBtn
{
    if(!_editBtn){
        _editBtn = [[UIButton alloc] init];
        //_editBtn.backgroundColor = UIColor.whiteColor;
        [_editBtn setTitle:@"编辑资料" forState:UIControlStateNormal];
        _editBtn.titleLabel.font = Fnt(10);
        [_editBtn setTitleColor:Color(@"#15193A") forState:UIControlStateNormal];
        [_editBtn addTarget:self action:@selector(editInfoActions) forControlEvents:UIControlEventTouchUpInside];
        
    }
    return _editBtn;
}


- (UIImageView *)dressUpImgView
{
    if (!_dressUpImgView) {
        _dressUpImgView = UIImageView.new;
        _dressUpImgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _dressUpImgView;
}

- (UIImageView *)avatarImgView {
    if (!_avatarImgView) {
        _avatarImgView = [[UIImageView alloc] init];
//        _avatarImgView.backgroundColor = [UIColor redColor];
        _avatarImgView.clipsToBounds = YES;
        _avatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarImgView.layer.borderColor = [UIColor whiteColor].CGColor;
        _avatarImgView.layer.borderWidth = 2.0f;
        _avatarImgView.userInteractionEnabled =YES;
        /*
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAvatarImg)];
        
        [_avatarImgView addGestureRecognizer:tap];*/
    }
    return _avatarImgView;
}

- (UILabel *)nickNameLabel {
    if (!_nickNameLabel) {
        _nickNameLabel = [[UILabel alloc] init];
        _nickNameLabel.textColor = KMainColor;
        _nickNameLabel.font = Fnt(15);
        _nickNameLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _nickNameLabel;
}

- (UIButton *)fzBtn
{
    if(!_fzBtn){
        _fzBtn = UIButton.new;
        _fzBtn.titleLabel.font =  Fnt(9);
        [_fzBtn setTitle:@"复制" forState:UIControlStateNormal];
        [_fzBtn addTarget:self action:@selector(fzActions:) forControlEvents:UIControlEventTouchUpInside];
        [_fzBtn setTitleColor:Color(@"#988B92") forState:UIControlStateNormal];
        GCViewBorderRadius(_fzBtn, 4, 1, Color(@"#988B92"));
        [_fzBtn mwui_setEnlargeEdgeWithLen:5];
        
    }
    return _fzBtn;
}

- (UILabel *)idLabel
{
    if(!_idLabel){
        _idLabel = UILabel.new;
        _idLabel.font = Fnt(10);
        _idLabel.textColor = Color(@"#988B92");
    }
    return _idLabel;
}

- (UIView *)signV {
    if (!_signV) {
        _signV = [[UIView alloc] init];
    }
    return _signV;
}

#pragma mark - actions

- (void)tapAvatarImg
{
    [self editInfoActions];
}

- (void)editInfoActions
{
    !self.operationHandler ?: self.operationHandler(GCMineOption_EditUserInfo);
}

- (void)fzActions:(UIButton *)button
{
    UIPasteboard.generalPasteboard.string = self.user.account ?: @"";
    [Global_lh_Current_VC.view showmsg:(@"复制成功")];
}

@end
