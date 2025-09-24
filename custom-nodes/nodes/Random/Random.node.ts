import {
	IExecuteFunctions,
	INodeExecutionData,
	INodeType,
	INodeTypeDescription,
	NodeApiError,
	NodeOperationError,
} from 'n8n-workflow';

import axios from 'axios';

export class Random implements INodeType {
	description: INodeTypeDescription = {
		displayName: 'Random',
		name: 'random',
		icon: 'file:random.svg',
		group: ['transform'],
		version: 1,
		subtitle: '={{$parameter["operation"]}}',
		description: 'Generate true random numbers using Random.org',
		defaults: {
			name: 'Random',
		},
		inputs: ['main'],
		outputs: ['main'],
		properties: [
			{
				displayName: 'Operation',
				name: 'operation',
				type: 'options',
				noDataExpression: true,
				options: [
					{
						name: 'True Random Number Generator',
						value: 'generateRandomNumber',
						description: 'Generate a true random number using Random.org API',
						action: 'Generate a true random number',
					},
				],
				default: 'generateRandomNumber',
			},
			{
				displayName: 'Minimum Value',
				name: 'min',
				type: 'number',
				default: 1,
				required: true,
				displayOptions: {
					show: {
						operation: ['generateRandomNumber'],
					},
				},
				description: 'The minimum value for the random number (inclusive)',
				placeholder: '1',
			},
			{
				displayName: 'Maximum Value',
				name: 'max',
				type: 'number',
				default: 100,
				required: true,
				displayOptions: {
					show: {
						operation: ['generateRandomNumber'],
					},
				},
				description: 'The maximum value for the random number (inclusive)',
				placeholder: '100',
			},
		],
	};

	async execute(this: IExecuteFunctions): Promise<INodeExecutionData[][]> {
		const items = this.getInputData();
		const returnData: INodeExecutionData[] = [];
		const operation = this.getNodeParameter('operation', 0);

		for (let i = 0; i < items.length; i++) {
			try {
				if (operation === 'generateRandomNumber') {
					const min = this.getNodeParameter('min', i) as number;
					const max = this.getNodeParameter('max', i) as number;

					// Validação dos parâmetros
					if (min > max) {
						throw new NodeOperationError(this.getNode(), 'O valor mínimo não pode ser maior que o valor máximo', {
							itemIndex: i,
						});
					}

					if (!Number.isInteger(min) || !Number.isInteger(max)) {
						throw new NodeOperationError(this.getNode(), 'Os valores mínimo e máximo devem ser números inteiros', {
							itemIndex: i,
						});
					}

					// Construir URL da API Random.org
					const apiUrl = `https://www.random.org/integers/?num=1&min=${min}&max=${max}&col=1&base=10&format=plain&rnd=new`;

					try {
						// Fazer requisição para Random.org
						const response = await axios.get(apiUrl, {
							timeout: 10000,
							headers: {
								'User-Agent': 'n8n-nodes-random/1.0.0',
							},
						});

						// Verificar se a resposta é válida
						if (response.status !== 200) {
							throw new NodeApiError(this.getNode(), response as any, {
								message: `Random.org API retornou status ${response.status}`,
								httpCode: response.status.toString(),
							});
						}

						// Processar o resultado
						const responseData = String(response.data).trim();
						const randomNumber = parseInt(responseData, 10);

						if (isNaN(randomNumber)) {
							throw new NodeOperationError(this.getNode(), 'Resposta inválida da API Random.org', {
								itemIndex: i,
							});
						}

						// Verificar se o número está dentro do range esperado
						if (randomNumber < min || randomNumber > max) {
							throw new NodeOperationError(this.getNode(), `Número gerado (${randomNumber}) está fora do range especificado (${min}-${max})`, {
								itemIndex: i,
							});
						}

						const executionData = this.helpers.constructExecutionMetaData(
							this.helpers.returnJsonArray({
								randomNumber,
								min,
								max,
								source: 'random.org',
								timestamp: new Date().toISOString(),
								apiUrl: apiUrl,
							}),
							{ itemData: { item: i } },
						);

						returnData.push(...executionData);
					} catch (error) {
						if (axios.isAxiosError(error)) {
							if (error.code === 'ENOTFOUND' || error.code === 'ENETUNREACH') {
								throw new NodeOperationError(this.getNode(), 'Não foi possível conectar à API Random.org. Verifique sua conexão com a internet.', {
									itemIndex: i,
								});
							}
							
							if (error.code === 'ECONNABORTED') {
								throw new NodeOperationError(this.getNode(), 'Timeout ao conectar com a API Random.org. Tente novamente.', {
									itemIndex: i,
								});
							}

							throw new NodeApiError(this.getNode(), error as any, {
								message: `Erro na requisição para Random.org: ${error.message}`,
								httpCode: error.response?.status?.toString(),
							});
						}
						throw error;
					}
				}
			} catch (error) {
				if (this.continueOnFail()) {
					const executionErrorData = this.helpers.constructExecutionMetaData(
						this.helpers.returnJsonArray({ error: error.message }),
						{ itemData: { item: i } },
					);
					returnData.push(...executionErrorData);
					continue;
				}
				throw error;
			}
		}

		return [returnData];
	}
}