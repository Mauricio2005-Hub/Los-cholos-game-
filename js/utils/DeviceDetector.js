// Detector de Dispositivo
class DeviceDetector {
    static detect() {
        const info = {
            isMobile: false,
            isTablet: false,
            isDesktop: false,
            deviceType: 'unknown',
            userAgent: navigator.userAgent,
            screenWidth: window.innerWidth,
            screenHeight: window.innerHeight,
            touchSupport: 'ontouchstart' in window || navigator.maxTouchPoints > 0,
            platform: navigator.platform
        };
        
        // Detectar tipo de dispositivo
        const ua = navigator.userAgent.toLowerCase();
        
        // Móvil
        if (/android|webos|iphone|ipod|blackberry|iemobile|opera mini/i.test(ua)) {
            info.isMobile = true;
            info.deviceType = 'mobile';
        }
        // Tablet
        else if (/ipad|android(?!.*mobile)|tablet/i.test(ua)) {
            info.isTablet = true;
            info.deviceType = 'tablet';
        }
        // Desktop
        else {
            info.isDesktop = true;
            info.deviceType = 'desktop';
        }
        
        // Verificación adicional por tamaño de pantalla
        if (window.innerWidth <= 768 && !info.isTablet) {
            info.isMobile = true;
            info.deviceType = 'mobile';
        } else if (window.innerWidth > 768 && window.innerWidth <= 1024) {
            info.isTablet = true;
            info.deviceType = 'tablet';
        }
        
        return info;
    }
    
    static logDeviceInfo() {
        const deviceInfo = this.detect();
        console.log('=== INFORMACIÓN DEL DISPOSITIVO ===');
        console.log('Tipo:', deviceInfo.deviceType);
        console.log('Móvil:', deviceInfo.isMobile);
        console.log('Tablet:', deviceInfo.isTablet);
        console.log('Desktop:', deviceInfo.isDesktop);
        console.log('Ancho:', deviceInfo.screenWidth);
        console.log('Alto:', deviceInfo.screenHeight);
        console.log('Soporte táctil:', deviceInfo.touchSupport);
        console.log('Plataforma:', deviceInfo.platform);
        console.log('User Agent:', deviceInfo.userAgent);
        console.log('===================================');
        
        return deviceInfo;
    }
}

