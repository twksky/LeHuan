#ifdef __OBJC__
#import <UIKit/UIKit.h>
#else
#ifndef FOUNDATION_EXPORT
#if defined(__cplusplus)
#define FOUNDATION_EXPORT extern "C"
#else
#define FOUNDATION_EXPORT extern
#endif
#endif
#endif

#import "dec_if.h"
#import "enc_if.h"
#import "if_rom.h"
#import "interf_dec.h"
#import "interf_enc.h"
#import "MWVoiceConverter.h"
#import "NarrowBandWavToAmr.h"
#import "wavreader.h"
#import "wavwriter.h"
#import "WidthBandWavToAmr.h"

FOUNDATION_EXPORT double MWVoiceConverterVersionNumber;
FOUNDATION_EXPORT const unsigned char MWVoiceConverterVersionString[];

