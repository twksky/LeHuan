//
//  GCReportImageCollectionViewCell.m
//  GCReport
//
//  Created by pst on 2022/2/21.
//

#import "QX9_GCReportImageCollectionViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCReportImageCollectionViewCell_MY7 ()

/** clearBtn */
@property (nonatomic, strong) UIButton *clearBtn;
/** addBtn */
@property (nonatomic, strong) UIButton *addBtn;

/** indexPath */
@property (nonatomic, strong) NSIndexPath *indexPath;

@end
@implementation QX9_GCReportImageCollectionViewCell_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data
/**
 *  更新图片
 *  image：图片
 *  indexPath：索引
 *  isAdd: 是否是添加图片
 */
-(void)updateWithImage:(UIImage *)image indexPath:(NSIndexPath *)indexPath isAdd:(BOOL)isAdd{
    self.indexPath = indexPath;
    if (!isAdd) {
        self.addBtn.hidden = YES;
        self.picImg.hidden = NO;
        self.picImg.image = image;
    }
    else{
        self.addBtn.hidden = NO;
        self.addBtn.hidden = NO;
        
    }
}

#pragma mark -- UI

-(void)configSubviews{
    [self picImg];
    [self addBtn];
    [self clearBtn];
}

/** picImg */
-(UIImageView *)picImg{
    if (!_picImg) {
        _picImg = [UIImageView new];
        _picImg.contentMode = UIViewContentModeScaleAspectFill;
        _picImg.backgroundColor = [UIColor lightGrayColor];
        GCViewRadius(_picImg, 6);
        [self.contentView addSubview:_picImg];
        [_picImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _picImg;
}
/** addBtn */
-(UIButton *)addBtn{
    if (!_addBtn) {
        _addBtn = [UIButton new];
        GCViewBorderRadius(_addBtn, 6, 2, GCColorFromString(@"DBDBDD"));
        _addBtn.backgroundColor = UIColor.whiteColor;
        _addBtn.userInteractionEnabled = NO;
        [_addBtn setImage:[GCReportModuleService imageNamed:@"report_add_icon"] forState:0];
        [self.contentView addSubview:_addBtn];
        [_addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _addBtn;
}
/** addBtn */
-(UIButton *)clearBtn{
    if (!_clearBtn) {
        _clearBtn = [UIButton new];
        [_clearBtn setImage:[GCReportModuleService imageNamed:@"report_clear_icon"] forState:0];
        [_clearBtn addTarget:self action:@selector(clearClicked:) forControlEvents:UIControlEventTouchUpInside];
        _picImg.userInteractionEnabled = YES;
        [self.picImg addSubview:_clearBtn];
        [_clearBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(15);
            make.right.top.equalTo(self.picImg);
        }];
    }
    return _clearBtn;
}

#pragma mark -- action

// 删除图片
-(void)clearClicked:(UIButton *)button{
    if ([self.delegate respondsToSelector:@selector(didClearImageWithInexPath:)]) {
        [self.delegate didClearImageWithInexPath:self.indexPath];
    }
}
@end
