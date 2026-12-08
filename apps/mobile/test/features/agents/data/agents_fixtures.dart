const sourceUrlJson = {
  'id': 's1',
  'type': 'URL',
  'status': 'PENDING',
  'fileName': null,
  'sizeBytes': null,
  'url': 'https://docs.ejemplo.com/guia',
  'createdAt': '2026-11-30T10:00:00.000Z',
};

const sourceFileJson = {
  'id': 's2',
  'type': 'FILE',
  'status': 'PENDING',
  'fileName': 'Catálogo.pdf',
  'sizeBytes': 2048,
  'url': null,
  'createdAt': '2026-11-30T11:00:00.000Z',
};

const agentSummaryJson = {
  'id': 'a1',
  'name': 'Tienda Natural',
  'description': 'Catálogo 2026',
  'status': 'DRAFT',
  'sourceCount': 2,
  'updatedAt': '2026-11-30T12:00:00.000Z',
};

const agentDetailJson = {
  ...agentSummaryJson,
  'createdAt': '2026-11-30T09:00:00.000Z',
  'sources': [sourceFileJson, sourceUrlJson],
};

// --- Spec 003 ---

const analysisReadyJson = {
  'status': 'READY',
  'updating': false,
  'failureCode': null,
  'summary': 'Tienda de productos naturales para el cuidado personal.',
  'suggestedType': 'SALES',
  'effectiveType': 'SALES',
  'typeOverride': null,
  'typeReason': 'Encontramos 4 productos con precio',
  'detectedCurrency': 'GTQ',
  'currency': 'GTQ',
  'currencyRequired': false,
  'productCount': 4,
  'productsPreview': [
    {
      'key': 'jabon de avena',
      'name': 'Jabón de avena',
      'price': '25.00',
      'documentPrices': ['25.00'],
      'corrected': false,
      'withdrawn': false,
      'review': 'NONE',
      'currency': null,
      'description': null,
      'uses': 'Piel sensible',
      'precautions': null,
    },
  ],
  'catalogReview': {'duplicates': 0, 'conflicts': 1, 'waiting': 2},
  'mcpServers': [
    {
      'url': 'https://mcp.tienda.com/mcp',
      'description': 'Pedidos',
      'allowed': true,
      'rejectionReason': null,
    },
  ],
  'analyzedAt': '2026-12-01T10:00:00.000Z',
};

final agentDetailWithAnalysisJson = {
  ...agentDetailJson,
  'effectiveType': 'SALES',
  'processing': false,
  'sources': [
    {...sourceFileJson, 'status': 'READY', 'failureCode': null},
    {...sourceUrlJson, 'status': 'FAILED', 'failureCode': 'NOT_FOUND'},
  ],
  'analysis': analysisReadyJson,
};
