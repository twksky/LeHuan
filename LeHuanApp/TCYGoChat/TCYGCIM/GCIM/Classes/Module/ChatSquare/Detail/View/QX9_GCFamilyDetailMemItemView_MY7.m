//
//  GCFamilyDetailMemItemView.m
//  GCIM
//
//  Created by Yufei on 2022/2/11.
//

#import "QX9_GCFamilyDetailMemItemView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
 

@interface QX9_GCFamilyDetailMemItemView_MY7 ()
//头像
@property (nonatomic, strong) UIImageView * headerV;
//名称
@property (nonatomic, strong) UILabel * nameLab;
//角色
@property (nonatomic, strong) YYLabel * roleLab;


/// 成员数据
@property (nonatomic, strong) GCFamilyMemberModel * member;

@end

@implementation QX9_GCFamilyDetailMemItemView_MY7

/// 设置成员数据
/// @param member 成员
- (void)setMemberInfo:(GCFamilyMemberModel *)member {
    
    self.member = member;
    [self.headerV sd_setImageWithURL:[NSURL URLWithString:[member.info.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
    self.nameLab.text = member.info.disPlayName;
    GCSetRedUserName(member.info, self.nameLab);
    
    [self setRoleLabInfo];
}

- (void)setRoleLabInfo {
    GCFamilyMemberRoleType role = _member.role;
    switch (role) {
        case GCFamilyMemberRoleTypeLeader:
        {
            self.roleLab.text = @"族长";
            self.roleLab.textColor = [UIColor whiteColor];
            self.roleLab.backgroundColor = GCColor_Red;
        }
            break;
        case GCFamilyMemberRoleTypeDeputyLeader:
        {
            self.roleLab.text = @"副族长";
            self.roleLab.textColor = [UIColor whiteColor];
            self.roleLab.backgroundColor = GCColorFromString(@"2C7AEF");
        }
            break;
        case GCFamilyMemberRoleTypeElder:
        {
            self.roleLab.text = @"长老";
            self.roleLab.textColor = GCColorFromString(@"2C7AEF");
            self.roleLab.backgroundColor = [UIColor whiteColor];
            self.roleLab.layer.borderColor = self.roleLab.textColor.CGColor;
            self.roleLab.layer.borderWidth = 1;
        }
            break;
        default:
        {
            self.roleLab.text = @"   ";
            self.roleLab.textColor = GCColorFromString(@"2C7AEF");
            self.roleLab.backgroundColor = [UIColor whiteColor];
            self.roleLab.layer.borderColor = self.roleLab.textColor.CGColor;
            self.roleLab.layer.borderWidth = 0;
        }
            break;
    }
    
}

+ (CGFloat)itemViewWidth {
    return 50;
}

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    
    [self addSubview:self.headerV];
    [self.headerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo([self.class itemViewWidth]);
        make.top.left.right.offset(0);
    }];
    self.headerV.layer.cornerRadius = 6;
    self.headerV.clipsToBounds = YES;
    
    [self addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.top.equalTo(self.headerV.mas_bottom).offset(4);
        make.height.greaterThanOrEqualTo(@15);
    }];
    
    [self addSubview:self.roleLab];
    [self.roleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(self.nameLab.mas_bottom).offset(4);
        make.bottom.offset(0);
    }];
    self.roleLab.layer.cornerRadius = 3;
    self.roleLab.clipsToBounds = YES;
    
}

#pragma mark- Event

#pragma mark- Getting

- (UIImageView *)headerV {
   if (!_headerV) {
       _headerV = [[UIImageView alloc] init];
       _headerV.backgroundColor = GCColor_Background;
       _headerV.userInteractionEnabled = NO;
       _headerV.contentMode = UIViewContentModeScaleAspectFill;
   }
   return _headerV;
}
       

- (UILabel *)nameLab {
   if (!_nameLab) {
       _nameLab = [[UILabel alloc] init];
       _nameLab.textColor = GCColor_Text4;
       _nameLab.font = GCFont_Regular(10);
       _nameLab.textAlignment = NSTextAlignmentCenter;
   }
   return _nameLab;
}
       

- (YYLabel *)roleLab {
   if (!_roleLab) {
       _roleLab = [[YYLabel alloc] init];
       _roleLab.font = GCFont_Regular(9);
       _roleLab.textContainerInset = UIEdgeInsetsMake(0, 3, 0, 3);
   }
   return _roleLab;
}


@end
