//
//  BSPangaturKeluwihan_Translations.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 01-05-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#ifndef Scuttlebutt_BSPangaturKeluwihan_Translations_h
#define Scuttlebutt_BSPangaturKeluwihan_Translations_h

#pragma mark Public

// enumeration
#define BSFMPurchaseInteractionOption                   BSPilihanInteraksiNumbas
#define BSFMPurchaseInteractionOptionNone               BSPilihanInteraksiNumbasSelo
#define BSFMPurchaseInteractionOptionPurchaseImmediate  BSPilihanInteraksiNumbasTukuMawon
#define BSFMPurchaseInteractionOptionPromptToPurchase   BSPilihanInteraksiNumbasTakonIjin

#define BSFMValidateFeature     BSPirsaniSaged
#define BSFMStartupVerify       BSWiwitanMbukteaken

#define BSFMFeatureValidationNotification   BSWartaKeluwihanSaged
#define BSFMFeatureIDKey                    BSKunciNamiKeluwihan
#define BSFMFeatureEnabledKey               BSKunciSaged

#define BSFMBasicLicenseProductID   BSNamiProdhukPalilahDasar

#pragma mark Private

#define BSFMGetBackgroundQueue  BSNyuwunAntreanLatarMburi
#define BSFMGetEnabledFeatures  BSNyuwunKeluwihanSaged
#define BSFMEnableFeature       BSAturKeluwihan

#define BSFMFeatureManager                          BSPangaturKeluwihan

#pragma mark - App Store only

#define BSFMGetAvailableProductByProductID          BSNyuwunProdhukSumadyaDeningNamiProdhuk
#define BSFMRequestCompletionBlockKey               BSKunciKotakPamungkasanPanjalukan
#define BSFMGetRequestCompletionBlocksByProductID   BSNyuwunKotakPamungkasanPanjalukanDeningNamiProdhuk
#define BSFMGetPendingProductRequests               BSNyuwunTimbaliProdhukMalihDitindakake
#define BSFMFirstRefreshReceiptCheckDone            BSRampungMriksaKuitansiSepindah

#pragma mark - Aquatic Prime

#define APSetKey                            BSAturKunci
#define APCreateDictionaryForLicenseData    BSGaweKamusKagemDataPalilah
#define APCreateDictionaryForLicenseFile    BSGaweKamusKagemBerkasPalilah
#define APVerifyLicenseData                 BSMbukteakenDataPalilah
#define APVerifyLicenseFile                 BSMbukteakenBerkasPalilah
#define APBlacklistAdd                      BSTambahDaftarCemeng
#define APSetBlacklist                      BSMaringiDaftarCemeng

#endif
