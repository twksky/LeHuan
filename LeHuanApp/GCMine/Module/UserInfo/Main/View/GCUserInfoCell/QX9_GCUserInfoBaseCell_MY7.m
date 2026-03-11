//
//  GCUserInfoBaseCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoBaseCell_MY7.h"
#import "GCPublic.h"



@interface QX9_GCUserInfoBaseCell_MY7 ()

/// 标题
@property (nonatomic, strong) UILabel * titleLab;
/// 右侧方向图标
@property (nonatomic, strong) UIImageView * rightArrowImgV;

/// 显示未设置描述
@property (nonatomic, strong) UILabel * desLab;

@end


@implementation QX9_GCUserInfoBaseCell_MY7

#pragma mark- Setting
- (void)setCanEdit:(BOOL)canEdit {
    _canEdit = canEdit;
    self.rightArrowImgV.hidden = !_canEdit;
}

/// 未设置的 默认显示
/// @param str 内容
- (void)setDesText:(NSString *)str title:(NSString *)title {
    self.desLab.hidden = NO;
    self.desLab.text = str;
    [self.desLab mas_remakeConstraints:^(MASConstraintMaker *make) {
       // make.top.offset(0);
        make.centerY.equalTo(self.rightArrowImgV.mas_centerY);
        make.right.equalTo(self.rightArrowImgV.mas_left);
        make.bottom.offset(-32);
    }];
    self.titleLab.text = title;
}

#pragma mark- init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.contentView.backgroundColor = UIColor.clearColor;
        self.backgroundColor = UIColor.clearColor;
        
        CGFloat offsetX = 18;
        [self.contentView addSubview:self.titleLab];
        [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(20);
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
           
        }];
        
        UIView *cornerView = self.cornerView;
        [self.contentView addSubview:self.shadowView];
        [self.contentView addSubview:cornerView];
        
        
        
        [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLab.mas_bottom).offset(5);
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
            make.height.greaterThanOrEqualTo(@(50));
            make.bottom.offset(-5);
        }];
        
        [self.shadowView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.cornerView).insets(UIEdgeInsetsMake(5, 5, 5, 5));
        }];
        
        
        [cornerView addSubview:self.rightArrowImgV];
        [self.rightArrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(16);
            make.right.offset(-16);
            make.top.offset(10);
            //make.centerY.equalTo(self.titleLab);
        }];
        
        [cornerView addSubview:self.desLab];
        [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.rightArrowImgV.mas_left);
            make.centerY.equalTo(self.rightArrowImgV);
        }];
        self.desLab.hidden = YES;
        
//        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//           // self.shadowView.
//            //LHLog(@"self.shadowView:%@",NSStringFromCGRect(self.shadowView.frame));
//            
//        });
        self.shadowView.layer.shadowColor = [UIColor colorWithRed:142/255.0 green:24/255.0 blue:234/255.0 alpha:0.14].CGColor;
        self.shadowView.layer.shadowOffset = CGSizeMake(0,0);
        self.shadowView.layer.shadowOpacity = 1;
        self.shadowView.layer.shadowRadius = 15;
        self.canEdit = NO;
    }
    return self;
}

#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = Color(@"#000000");
        _titleLab.font = Fnt(12);
    }
    return _titleLab;
}

- (UIImageView *)rightArrowImgV {
    if (!_rightArrowImgV) {
        _rightArrowImgV = [[UIImageView alloc] init];
        _rightArrowImgV.image = [UIImage imageNamed:@"userInfoRightArrow"];
        _rightArrowImgV.hidden = YES;
    }
    return _rightArrowImgV;
}


- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text3;
       _desLab.font = Fnt(12);
   }
   return _desLab;
}

- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = [UIColor whiteColor];
        _cornerView.layer.borderColor = [UIColor colorWithRed:191/255.0 green:174/255.0 blue:208/255.0 alpha:1.0].CGColor;
        _cornerView.layer.borderWidth = 0.3;
        GCViewRadius(_cornerView, 10);
    }
    return _cornerView;
}

- (UIView *)shadowView
{
    if (!_shadowView) {
        _shadowView = UIView.new;
        _shadowView.backgroundColor = [UIColor whiteColor];
       
        
    }
    return _shadowView;
}

@end
