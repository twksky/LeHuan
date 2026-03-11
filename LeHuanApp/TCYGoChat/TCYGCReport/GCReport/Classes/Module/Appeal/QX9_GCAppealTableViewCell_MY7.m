//
//  GCAppealTableViewCell.m
//  GCReport
//
//  Created by xqh on 2022/3/7.
//

#import "QX9_GCAppealTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFModule/AFTextModule.h>
#import "TZImagePickerController.h"

@interface QX9_GCAppealTableViewCell_MY7 ()<UITextViewDelegate>

@property (nonatomic, strong) UILabel *titleLab;

@property (nonatomic, strong) UILabel *idCardLab;

@property (nonatomic, strong) UITextField *descTF;

@property (nonatomic, strong) UITextView *descTextView;

@property (nonatomic, strong) UIView *uploadBgView;

@end

@implementation QX9_GCAppealTableViewCell_MY7

- (UIView *)uploadBgView {
    if (!_uploadBgView) {
        _uploadBgView = [UIView new];
        [self.contentView addSubview:_uploadBgView];
    }
    return _uploadBgView;
}

- (UITextView *)descTextView {
    if (!_descTextView) {
        _descTextView = [UITextView new];
        _descTextView.font = GCFont_Regular(14);
        _descTextView.textColor = GCColor_Text1;
        _descTextView.module.maxLenght = 200;
        _descTextView.delegate = self;
        [self.contentView addSubview:_descTextView];
    }
    return _descTextView;
}


- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [UILabel new];
        _titleLab.font = GCFont_Regular(16);
        _titleLab.textColor = GCColor_Text1;
    }
    return _titleLab;
}
- (UILabel *)idCardLab {
    if (!_idCardLab) {
        _idCardLab = [UILabel new];
        _idCardLab.font = GCFont_Regular(14);
        _idCardLab.numberOfLines = 3;
        _idCardLab.textColor = GCColor_Text4;
        [self.contentView addSubview:_idCardLab];
    }
    return _idCardLab;
}


- (UITextField *)descTF {
    if (!_descTF) {
        _descTF = [UITextField new];
        _descTF.font = GCFont_Regular(16);
        _descTF.textColor = GCColor_Text1;
        [_descTF addTarget:self action:@selector(textChange:) forControlEvents:(UIControlEventEditingChanged)];
        [self.contentView addSubview:_descTF];
    }
    return _descTF;
}


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}


- (void)configSubviews {
    
    [self.contentView addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(16);
        make.width.mas_equalTo(73);
    }];
    
}

- (void)setModel:(QX9_GCAppealCellModel_MY7 *)model {
    _model = model;
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:model.title attributes:@{NSForegroundColorAttributeName:GCColor_Text1,NSFontAttributeName:GCFont_Regular(16)}];
    
    NSRange range = [model.title rangeOfString:@"*"];
    [attrStr setAttributes:@{NSForegroundColorAttributeName:GCColor_Red,NSFontAttributeName:GCFont_Regular(16)} range:range];
    self.titleLab.attributedText = attrStr;
    
    
    if (model.type == GCAppealCellType_InputNum ||
        model.type == GCAppealCellType_InputNoEmoji) {
        [self.descTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.titleLab.mas_right).offset(10);
            make.centerY.equalTo(self.titleLab.mas_centerY);
            make.right.offset(-10);
        }];
        self.descTF.keyboardType = model.type == GCAppealCellType_InputNum ? UIKeyboardTypeNumberPad : UIKeyboardTypeDefault;
        if (model.type == GCAppealCellType_InputNoEmoji) {
            self.descTF.module.restrictOption = AFInputRestrictionOptionNotEmoji;
        } else {
            self.descTF.module.restrictOption =AFInputRestrictionOptionOnlyNumber;
        }
        self.descTF.placeholder = model.desc;
        
    } else if (model.type == GCAppealCellType_IdCard) {
        [self.idCardLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLab.mas_bottom).offset(12);
            make.left.offset(16);
            make.right.offset(0);
        }];
        self.idCardLab.text = model.desc;
        
        [self.uploadBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.idCardLab.mas_bottom).offset(12);
            make.left.right.bottom.offset(0);
        }];
        
        [self createUplodaView];
    } else if (model.type == GCAppealCellType_Reason) {
        [self.descTextView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLab.mas_bottom).offset(12);
            make.left.offset(16);
            make.right.offset(-16);
            make.height.mas_equalTo(120);
        }];
        self.descTextView.module.placeholderLb.font = GCFont_Regular(16);
        self.descTextView.module.placeholderLb.textColor = GCColor_Text4;
        self.descTextView.module.placeholderLb.text = model.desc;
    }
}



- (void)createUplodaView {
    
    NSArray *array = @[@"手持身份证",@"身份证正面照",@"身份证反面照"];
    
    for (UIView *v in self.uploadBgView.subviews) {
        [v removeFromSuperview];
    }
    
    for (int i = 0; i < array.count; i ++) {
        NSString *title = array[i];
        
        UIView *bgV = [UIView new];
        [self.uploadBgView addSubview:bgV];
        
        [bgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.offset(0);
            make.left.offset(Screen_W/3.0 * i);
            make.width.mas_equalTo(Screen_W/3.0);
        }];
        
        
        UILabel *lab = UILabel.new;
        lab.font = GCFont_Regular(12);
        lab.textColor = GCColor_Text3;
        lab.textAlignment = NSTextAlignmentCenter;
        lab.text = title;
        [bgV addSubview:lab];
        
        UIImageView *imgV = [UIImageView new];
        imgV.backgroundColor = GCColorFromString(@"#EEEEEF");
        imgV.contentMode = UIViewContentModeScaleAspectFit;
        [imgV roundCornerRadius:4 borderWidth:0 borderColor:nil];
        [imgV setImage:[GCReportModuleService imageNamed:[NSString stringWithFormat:@"icon_appeal_idCard_%d",i]]];
        if ([self.model.images[i] isKindOfClass:UIImage.class]) {
            [imgV setImage:self.model.images[i]];
        }
        [bgV addSubview:imgV];
        
        UIButton *btn = [UIButton new];

        [btn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        [btn roundCornerRadius:8 borderWidth:1 borderColor:GCColor_Red];
        [btn setContentEdgeInsets:UIEdgeInsetsMake(0, 11, 0, 11)];
        btn.titleLabel.font = GCFont_Regular(14);
        [btn setTitle:@"上传" forState:UIControlStateNormal];
        btn.tag = 1000+i;
        
        [btn addTarget:self action:@selector(uploadImgs:) forControlEvents:UIControlEventTouchUpInside];
        [bgV addSubview:btn];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.centerX.offset(0);
            make.height.mas_equalTo(24);
        }];
        
        [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(lab.mas_bottom).offset(8);
            make.centerX.offset(0);
            make.height.mas_equalTo(68);
            make.width.mas_equalTo(105);
        }];
        
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.width.mas_equalTo(64);
            make.height.mas_equalTo(30);
            make.top.equalTo(imgV.mas_bottom).offset(8);
        }];

    }
    
}


- (void)textChange:(UITextField *)textField {
    self.model.inputStr = textField.text;
}


- (void)textViewDidChange:(UITextView *)textView {
    self.model.inputStr = textView.text;
}

- (void)uploadImgs:(UIButton *)sender {
    [self.descTextView resignFirstResponder];
    [self.descTF resignFirstResponder];
    NSInteger i = sender.tag -1000;
    __weak typeof(self) weakSelf = self;
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowPreview = NO;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        imagePickerController.didFinishPickingPhotosHandle = ^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isSelectOriginalPhoto) {
            [weakSelf.model.images replaceObjectAtIndex:i withObject:photos[0]];
            [weakSelf createUplodaView];
        };
        [weakSelf.viewController presentViewController:imagePickerController animated:YES completion:nil];
    }];

}


- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
