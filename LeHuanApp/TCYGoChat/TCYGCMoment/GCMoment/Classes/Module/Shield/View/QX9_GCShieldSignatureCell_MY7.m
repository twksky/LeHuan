//
//  GCShieldSignatureCell.m
//  GCMoment
//
//  Created by Yufei on 2022/1/29.
//

#import "QX9_GCShieldSignatureCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/NSDate+Extension.h>
 
#import <AFNetworking/UIButton+AFNetworking.h>

@interface QX9_GCShieldSignatureCell_MY7 ()

/// 签名
@property (nonatomic, strong) UILabel * signatureLab;
/// 时间
@property (nonatomic, strong) UILabel * signatureTimeLab;


/// 签名背景
@property (nonatomic, strong) UIImageView * signBg;


@end


@implementation QX9_GCShieldSignatureCell_MY7

- (void)setCellData:(GCShieldMomentItem *)data {

    [super setCellData:data];

    self.signatureLab.text = data.moment.signature.text;
    self.signatureTimeLab.text =  [NSString stringWithFormat:@"%@#个性签名",[NSDate timeWithTimestamp:data.moment.createTime/1000 formate:@"yyyy-MM-dd"]];
    
    [self.contentView layoutIfNeeded];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    [super setupView];
    
    UIImageView * signBg = [UIImageView new];
    signBg.contentMode = UIViewContentModeScaleToFill;
    [self.contentView addSubview:signBg];
    [signBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameLab.mas_bottom).offset(16);
        make.left.equalTo(self.nameLab);
        make.right.equalTo(self.nameLab);
        make.height.mas_equalTo(102);
    }];
    signBg.layer.cornerRadius = 6;
    signBg.clipsToBounds = YES;
    
    UIImage * signBgImg = [[UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#FFF1F5"),GCColorFromString(@"#FFFAFB")] type:MWUIImageGradientTypeHorizontal locations:@[@0.0,@1] size:CGSizeMake(100, 100) cornerRadiusArray:nil] resizableImageWithCapInsets:UIEdgeInsetsMake(30, 30, 30, 30) resizingMode:UIImageResizingModeStretch];
    
    signBg.image = signBgImg;
    self.signBg = signBg;

    
    UIImageView * signBgIcon = [UIImageView new];
    signBgIcon.image = [GCMineModuleService imageNamed:@"moment_bg_signature"];
    [signBg addSubview:signBgIcon];
    [signBgIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.bottom.offset(0);
    }];
    
    [signBg addSubview:self.signatureLab];
    [self.signatureLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.offset(16);
        make.right.offset(-16);
    }];
    
    [signBg addSubview:self.signatureTimeLab];
    [self.signatureTimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.bottom.offset(-16);
    }];
    
    
    [self.contentView addSubview:self.cancelBlockBtn];
    [self.cancelBlockBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(signBg.mas_bottom).offset(10);
        make.right.offset(-16);
        make.bottom.offset(-16);
        make.height.mas_equalTo(26);
    }];
}


#pragma mark- Event

#pragma mark- Getting
- (UILabel *)signatureLab {
    if (!_signatureLab) {
        _signatureLab = [[UILabel alloc] init];
        _signatureLab.textColor = GCColorFromString(@"#A0485D");
        _signatureLab.font = GCFont_Regular(14);
        _signatureLab.numberOfLines = 2;
    }
    return _signatureLab;
}
        
 
- (UILabel *)signatureTimeLab {
    if (!_signatureTimeLab) {
        _signatureTimeLab = [[UILabel alloc] init];
        _signatureTimeLab.textColor = GCColorFromString(@"#DD94A6");
        _signatureTimeLab.font = GCFont_Regular(10);
    }
    return _signatureTimeLab;
}

@end
