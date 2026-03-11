//
//  QX9_GCMineUserInfoCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineUserInfoCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIView+Gradient.h"
#import "UIButton+MWExtension.h"
#import "QX9_GCSignView_MY7.h"

@interface QX9_GCMineUserInfoCell_MY7 ()

@property (nonatomic, strong)UIView *containerBg;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UIButton *editBtn;
@property (nonatomic, strong)UIImageView *avatarImgView;
@property (nonatomic, strong)UILabel *nickNameLabel;

@property (nonatomic, strong)UILabel *idLabel;
@property (nonatomic, strong)UIButton *fzBtn;
@property (nonatomic, strong)UIImageView *vipImg;
@property (nonatomic, strong)UIView *signV;
@property (nonatomic, strong)GCUserModel *user;


@end

@implementation QX9_GCMineUserInfoCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor whiteColor];
        [self setupUI];
    }
    return self;
}


- (void)setupUI
{
    CGFloat topOffsetY = 25 + StatusBar_H;
    CGFloat titleH = 20;
    CGFloat title_img_y = 15;
    CGFloat imgH = 66;
    CGFloat imgBottomOffsetY = 20;
    CGFloat containerViewH = topOffsetY + titleH+ title_img_y + imgH +imgBottomOffsetY;
   
    
    UIColor *color1 = [UIColor colorWithHexString:@"#FFC4EA"];
    UIColor *color2 = [UIColor colorWithHexString:@"#FFFFFF"];
    CGFloat offsetX = 16;
    
    [self.containerBg setupGradientViewUpDownWithColors:@[color1,color2]];
    [self.contentView addSubview:self.containerBg];
    [self.containerBg addSubview:self.titleLabel];
    [self.containerBg addSubview:self.editBtn];
    
    [self.containerBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.contentView);
        make.height.equalTo(@(containerViewH));
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containerBg.mas_top).offset(topOffsetY);
        make.left.equalTo(self.containerBg.mas_left).offset(offsetX);
        make.height.equalTo(@(titleH));
    }];
    
    
    self.editBtn.frame = CGRectMake(0, 0, 60, 20);
    
    [self.editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.titleLabel.mas_centerY).offset(0);
        make.right.equalTo(self.containerBg.mas_right).offset(-offsetX);
        make.width.equalTo(@(60));
        make.height.equalTo(@(20));
       
    }];
  
    
    // 用户信息
    [self.containerBg addSubview:self.avatarImgView];
    [self.containerBg addSubview:self.nickNameLabel];
    
    [self.avatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(title_img_y);
        make.left.equalTo(self.titleLabel.mas_left);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgH));
    }];
    self.avatarImgView.layer.cornerRadius = imgH/2.0f;
    
    [self.nickNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarImgView.mas_top).offset(12);
        make.left.equalTo(self.avatarImgView.mas_right).offset(10);
        make.height.equalTo(@(18));
       
    }];
   

    
    [self.containerBg addSubview:self.idLabel];
    [self.containerBg addSubview:self.fzBtn];
    
    [self.idLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.avatarImgView.mas_bottom).offset(-13);
        make.left.equalTo(self.avatarImgView.mas_right).offset(10);
        make.height.equalTo(@(18));
    }];
    
    [self.fzBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.idLabel.mas_centerY);
        make.left.equalTo(self.idLabel.mas_right).offset(5);
        make.height.equalTo(@(14));
        make.width.equalTo(@(28));
    }];
    
    [self.containerBg addSubview:self.vipImg];
    [self.vipImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.avatarImgView.mas_right).offset(-10);
        make.centerY.equalTo(self.avatarImgView.mas_bottom).offset(-10);
        make.height.equalTo(@(25));
        make.width.equalTo(@(26));
    }];
    
    [self.containerBg addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nickNameLabel.mas_right).offset(10);
        make.centerY.equalTo(self.nickNameLabel);
        make.height.mas_equalTo(18);
    }];
}


- (void)updateCell:(GCUserModel *)user
{
    _user = user;
    self.idLabel.text = [NSString stringWithFormat:@"ID：%@",user.account ?: @""];
    [self.avatarImgView sd_setImageWithURL:[NSURL URLWithString:user.avatar] placeholderImage:PlaceholderImage_Default];
    self.nickNameLabel.text = user.nickname;
    GCSetRedUserName(user, self.nickNameLabel);
    
    if([user.vip isVip]){
        self.vipImg.hidden = NO;
    }else{
        self.vipImg.hidden = YES;
    }
    [self updateSignView:user];
}


- (void)updateSignView:(GCUserModel *)userInfo
{
    NSMutableArray * signDataArr = [NSMutableArray array];
    //年龄性别
    if (userInfo.wealth.level > 0) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeRich),@"value": [NSString stringWithFormat:@"%@",@(userInfo.wealth.level)]}];
    }
    if (userInfo.charm.level > 0) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeFavorite),@"value": [NSString stringWithFormat:@"%@",@(userInfo.charm.level)]}];
    }

    if (userInfo.noble) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeNoble),@"value":NoneNullString(userInfo.noble.name) ,@"iconUrl":userInfo.noble.icon?:@""}];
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
        
    }
    return _containerBg;
}

- (UIButton *)editBtn
{
    if(!_editBtn){
        _editBtn = [[UIButton alloc] init];
        _editBtn.backgroundColor = UIColor.whiteColor;
        [_editBtn setTitle:@"编辑资料" forState:UIControlStateNormal];
        _editBtn.titleLabel.font = GCFont(10);
        [_editBtn setTitleColor:[UIColor colorWithHexString:@"#FF5A96"] forState:UIControlStateNormal];
        [_editBtn addTarget:self action:@selector(editInfoActions) forControlEvents:UIControlEventTouchUpInside];
        GCViewRadius(_editBtn, 10);
        
    }
    return _editBtn;
}

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Medium(18);
        _titleLabel.text = @"我的";
        _titleLabel.textColor = [UIColor colorWithHexString:@"#0D080C"];
    }
    return _titleLabel;
}


- (UIImageView *)avatarImgView {
    if (!_avatarImgView) {
        _avatarImgView = [[UIImageView alloc] init];
        _avatarImgView.backgroundColor = [UIColor redColor];
        _avatarImgView.clipsToBounds = YES;
        _avatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarImgView.layer.borderColor = [UIColor whiteColor].CGColor;
        _avatarImgView.layer.borderWidth = 2.0f;
    }
    return _avatarImgView;
}

- (UILabel *)nickNameLabel {
    if (!_nickNameLabel) {
        _nickNameLabel = [[UILabel alloc] init];
        _nickNameLabel.textColor = GCColor_Text1;
        _nickNameLabel.font = GCFont_Medium(15);
    }
    return _nickNameLabel;
}

- (UIButton *)fzBtn
{
    if(!_fzBtn){
        _fzBtn = UIButton.new;
        _fzBtn.titleLabel.font =  GCFont(9);
        [_fzBtn setTitle:@"复制" forState:UIControlStateNormal];
        [_fzBtn addTarget:self action:@selector(fzActions:) forControlEvents:UIControlEventTouchUpInside];
        [_fzBtn setTitleColor:[UIColor colorWithHexString:@"#988B92"] forState:UIControlStateNormal];
        GCViewBorderRadius(_fzBtn, 4, 1, [UIColor colorWithHexString:@"#988B92"]);
        [_fzBtn mwui_setEnlargeEdgeWithLen:5];
        
    }
    return _fzBtn;
}

- (UILabel *)idLabel
{
    if(!_idLabel){
        _idLabel = UILabel.new;
        _idLabel.font = GCFont(10);
        _idLabel.textColor = [UIColor colorWithHexString:@"#988B92"];
    }
    return _idLabel;
}

- (UIImageView *)vipImg
{
    if(!_vipImg){
        _vipImg = UIImageView.new;
        _vipImg.image = [GCMineModuleService imageNamed:@"vip_personal_tag"];
        _vipImg.hidden = YES;
        
    }
    return _vipImg;
}

- (UIView *)signV {
    if (!_signV) {
        _signV = [[UIView alloc] init];
    }
    return _signV;
}

#pragma mark - actions

- (void)editInfoActions
{
   
    !self.operationHandler ?: self.operationHandler(GCMineOption_EditUserInfo);
}

- (void)fzActions:(UIButton *)button
{
    UIPasteboard.generalPasteboard.string = self.user.account ?: @"";
    MWToast.showMsg(@"复制成功");
}

@end
