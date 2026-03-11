//
//  GCSettingSwitchCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/19.
//

#import "QX9_GCSettingSwitchCell_MY7.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCSettingSwitchCell_MY7 ()

@property (nonatomic, strong)UIView *cornerView;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;

/// 描述
@property (nonatomic, strong) UILabel * desLab;

        
/// 开关按钮
@property (nonatomic, strong) QX9_GCCommonSwitchView_MY7 * openView;

@property (nonatomic, strong) QX9_GCSettingCellSwitchItemModel_MY7 * item;

@end

@implementation QX9_GCSettingSwitchCell_MY7

#pragma mark- data

/// 载入数据
/// @param item 数据
- (void)loadCellDate:(QX9_GCSettingCellItemModel_MY7 *)item {
    self.item = (QX9_GCSettingCellSwitchItemModel_MY7 *)item;
    self.titleLab.text = self.item.title;
    //[self.switchV setOn:self.item.isOn];
    [self.openView setSwithOpen:self.item.isOn];
    
    CGFloat spaceY = 13;
    
    if (self.item.des.length) {
        self.desLab.text = self.item.des;
        if (self.item.desIsInBottom) {
            
            [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.offset(spaceY);
                make.left.offset(16);
               // make.bottom.offset(-16);
            }];
            
            
            [self.desLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.titleLab.mas_bottom).offset(12);
                make.left.offset(16);
                make.right.offset(-16);
                make.bottom.offset(-16);
            }];
            
        } else {
            
            [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.offset(spaceY);
                make.left.offset(16);
                make.bottom.offset(-spaceY);
            }];
            [self.desLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.titleLab.mas_right).offset(10);
               // make.top.offset(16);
                make.right.lessThanOrEqualTo(self.openView.mas_left).offset(-10);
                make.centerY.equalTo(self.titleLab.mas_centerY);
               // make.bottom.offset(-16);
            }];
            
        }
        
//        if (self.item.desColor) {
//            self.desLab.textColor = self.item.desColor;
//        }
        
    } else {
        self.desLab.text = @"";
        
        [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(spaceY);
            make.left.offset(16);
            make.bottom.offset(-spaceY);
        }];
        
        [self.desLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.titleLab.mas_right).offset(10);
           // make.top.offset(16);
            make.height.equalTo(self.titleLab);
            make.centerY.equalTo(self.titleLab.mas_centerY);
            make.right.lessThanOrEqualTo(self.openView.mas_left).offset(-10);
            //make.bottom.offset(-16);
        }];
    }
    
    
}

#pragma mark- init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        
        [self setupView];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cellClickAction)];
        [self.contentView addGestureRecognizer:tap];
    }
    return self;
}

//布局
- (void)setupView {
    
    [self.contentView addSubview:self.cornerView];
    
    UIView *cornerView = self.cornerView;
    CGFloat offsetX = 10;
    
    [cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.bottom.offset(-10);
    }];
    
    [cornerView addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.left.offset(16);
        make.bottom.offset(-16);
        
       // make.centerY.offset(0);
    }];
    
    [cornerView addSubview:self.openView];
    [self.openView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.equalTo(self.titleLab.mas_centerY);
        make.width.height.equalTo(@(30));
    }];
    
    [cornerView addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab.mas_right).offset(10);
        make.centerY.equalTo(self.titleLab.mas_centerY);
       // make.top.offset(16);
        make.right.lessThanOrEqualTo(self.openView.mas_left).offset(-10);
       // make.bottom.offset(-16);
    }];
}

#pragma mark- Event
/// cell点击回调
- (void)cellClickAction {
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
}
/// 开关状态改变
/// @param sender 开关
/*
- (void)switchChange:(UISwitch *)sender {
 
    !self.item.switchChangeHandler ?: self.item.switchChangeHandler(sender.isOn,sender);
}*/

- (void)switchChange {
 
    !self.item.switchChangeHandler ?: self.item.switchChangeHandler(self.openView.isOn,self.openView);
}

#pragma mark- Getting

- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_cornerView, 10);
    }
    return _cornerView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Regular(16);
    }
    return _titleLab;
}

- (QX9_GCCommonSwitchView_MY7 *)openView
{
    if (!_openView) {
        _openView = QX9_GCCommonSwitchView_MY7.new;
        WeakSelf(self);
        [_openView setSwitchHandler:^(BOOL open) {
            [weakself switchChange];
        }];
    }
    return _openView;
}

/*
- (UISwitch *)switchV {
    if (!_switchV) {
        _switchV = [[UISwitch alloc] init];
//        _switchV.tintColor = GCColor_Background;
        _switchV.onTintColor = GCColor_Red;
        [_switchV addTarget:self action:@selector(switchChange:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _switchV;
}*/


- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Regular(14);
        _desLab.numberOfLines = 0;
    }
    return _desLab;
}
@end

